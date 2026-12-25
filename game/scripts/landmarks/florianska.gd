extends "res://scripts/landmarks/shared.gd"
## The houses round St Florian's cathedral, whole, from the 3D view and street photos (2026-12-23):
## ul. Floriańska 2A, 3A, 6, 8, 10 and 12, the tower at Plac Weteranów 1863 roku and the blocks behind it,
## ul. Kłopotowskiego 36-38 with the old school yard, Hotel Hit, Centrum Praha and the Praski hospital's
## emergency wing. Specs docs/landmarks/specs/florianska_houses.md and centrum_praha.md.
## Every house is a list of masses: a ring, its heights, a look (FK_LOOKS) and one letter a side.

## Outline first points (OSM) of each site's buildings: they are what the site replaces. Two buildings
## that start at one point (36 and 38 at their shared wall) are listed twice: each entry takes the next.
const FK_SITES := {
	"florianska_6": [Vector2(621.1, -2024.0)],
	"florianska_8": [Vector2(544.6, -2024.3)],
	"florianska_10": [Vector2(517.8, -2035.5), Vector2(509.1, -2037.4)],
	"florianska_3a": [Vector2(557.8, -1975.4)],
	"florianska_2a": [Vector2(698.2, -2010.8), Vector2(687.7, -2024.4), Vector2(666.4, -1998.8)],
	"weteranow_1": [Vector2(445.8, -2041.0), Vector2(457.1, -2041.2)],
	"weteranow_tyl": [Vector2(481.5, -2043.2), Vector2(502.7, -2054.8), Vector2(509.7, -2059.5), Vector2(469.8, -2073.5)],
	"klopotowskiego_36": [Vector2(839.1, -2011.9), Vector2(839.1, -2011.9), Vector2(854.5, -1992.2), Vector2(825.8, -1987.5)],
	"klopotowskiego_school": [Vector2(742.1, -2076.7), Vector2(709.9, -2054.6), Vector2(728.6, -2042.2),
			Vector2(722.0, -2035.3), Vector2(707.7, -2043.5), Vector2(696.7, -2072.1)],
	"klopotowskiego_manor": [Vector2(793.1, -2009.5), Vector2(791.9, -2044.8), Vector2(786.6, -2030.6), Vector2(781.8, -2037.8)],
	"hotel_hit": [Vector2(813.2, -2060.2)],
	"sor_praski": [Vector2(286.5, -1940.1)],
	"centrum_praha": [Vector2(794.7, -1929.8)],
}
const FK_GLASS := Color("#39444c")
const FK_SHOP := Color("#4a585e")
const FK_WHITE := Color("#eceae3")
const FK_SLATE := Color("#545d6b")
const FK_METAL := Color("#a2b3c3")      # pale seamed sheet roofs
const FK_GREEN := Color("#5f9377")      # Floriańska 8's green sheet mansard
const FK_ORANGE := Color("#a3705c")     # Floriańska 6's clinker
const FK_CREAM := Color("#e6dcc2")
const FK_STONE := Color("#d9cfb6")

## A look: wall, frame, first sill, storey, storeys, bay, half width and height of the glass,
## plinth colour and height, balcony rail and slab colours.
const FK_LOOKS := {
	"white": [Color("#e9e7e0"), Color("#5a4a44"), 4.6, 2.95, 6, 3.6, 0.72, 1.5, Color("#cfc9bb"), 3.4, Color("#4b4a4a"), Color("#e9e7e0")],
	"clinker": [FK_ORANGE, Color("#6a3f33"), 4.8, 2.95, 6, 3.5, 0.78, 1.5, Color("#8d8f90"), 3.6, Color("#ded6c8"), Color("#e4ddd0")],
	"curve": [Color("#e4e1da"), Color("#4e4b4c"), 4.3, 2.9, 5, 3.7, 0.95, 1.4, Color("#c9c4ba"), 3.2, Color("#8b8d90"), Color("#e4e1da")],
	"cream_tall": [Color("#e3d5b2"), Color("#f2eee2"), 4.7, 3.1, 5, 2.55, 0.52, 1.7, Color("#a2513e"), 3.9, Color("#33363a"), Color("#d8cba9")],
	"olive": [Color("#c6c9b6"), Color("#f0ede2"), 4.3, 2.95, 4, 2.9, 0.62, 1.5, Color("#a7a48f"), 3.6, Color("#5b5f60"), Color("#d6d2b6")],
	"tower": [Color("#e8e5dd"), Color("#f4f2ec"), 5.4, 2.8, 11, 3.6, 0.8, 1.25, Color("#d9d5ca"), 3.6, Color("#e2b79a"), Color("#e8e5dd")],
	"peach": [Color("#e2bd9d"), Color("#f2eee6"), 4.4, 2.75, 8, 3.2, 0.7, 1.35, Color("#cdb7a2"), 3.2, Color("#e8dccb"), Color("#e8dccb")],
	"yard": [Color("#dccfa9"), Color("#f2eee6"), 4.4, 2.9, 4, 3.1, 0.65, 1.4, Color("#c3b797"), 3.2, Color("#6a6d6e"), Color("#dccfa9")],
	"palace": [Color("#ece1c4"), Color("#f7f3e8"), 1.1, 3.3, 2, 2.6, 0.5, 1.6, Color("#cabf9f"), 0.7, FK_SLATE, FK_CREAM],
	"flor3a": [Color("#e9e4d6"), Color("#6b5b50"), 4.9, 3.1, 5, 3.0, 0.62, 1.55, Color("#c9b78f"), 3.9, FK_SLATE, FK_CREAM],
	"tenement": [Color("#c9c3b6"), Color("#efece4"), 4.7, 3.25, 4, 2.7, 0.55, 1.85, Color("#a89f90"), 4.0, Color("#4a4c50"), Color("#b9b2a4")],
	"school": [Color("#e4d3a6"), Color("#7a6a58"), 1.9, 3.7, 4, 2.6, 0.55, 1.9, Color("#c4b48c"), 1.2, FK_SLATE, FK_CREAM],
	"hit": [Color("#efe7d3"), Color("#5a5d60"), 4.2, 3.0, 6, 3.2, 0.7, 1.5, Color("#b9b2a4"), 3.4, FK_SLATE, FK_CREAM],
	"sor": [Color("#d8dadb"), Color("#f2f3f3"), 1.4, 3.35, 5, 1.9, 0.7, 1.6, Color("#a9adb0"), 0.8, FK_SLATE, FK_WHITE],
}


func _find_florianska() -> void:
	for key: String in FK_SITES:
		var rings: Array = []
		var taken: Array[Dictionary] = []
		for first: Vector2 in FK_SITES[key]:
			for building: Dictionary in data.get("buildings", []):
				var p: Array = building["p"]
				if p.size() >= 6 and Vector2(p[0], p[1]).distance_to(first) < 0.15 \
						and not taken.any(func(b: Dictionary) -> bool: return is_same(b, building)):
					rings.append(_pts(p))
					taken.append(building)
					break
		if rings.is_empty() and key == "centrum_praha":
			rings.append(_landmark("Centrum Praha"))   # a named outline: the sectors keep it with the landmarks
		if rings.size() != (FK_SITES[key] as Array).size():
			continue
		var zone := rings.duplicate()
		for ring: PackedVector2Array in rings:
			var c := _centre(ring)
			if not Geometry2D.is_point_in_polygon(c, ring):
				zone.append(_square(c, 0.4))
		_add_site(key, zone)
		sites[-1]["parts"] = rings


# --- the houses' shared masses ---

## The mapped outlines are the car's walls, unless the house stands on open columns (`walls` false: it
## then places its own at street level).
func _fk_begin(site: Dictionary, walls := true) -> Array:
	var parts: Array = site["parts"]
	_g = _ground_under(parts[0])
	_mode = M_STONE
	_face = 0.0
	if walls:
		for ring: PackedVector2Array in parts:
			_collide(ring)
	return parts


func _fk_ring(flat: Array) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for k in range(0, flat.size(), 2):
		ring.append(Vector2(flat[k], flat[k + 1]))
	return ring


## One mass: walls from the ground (or `base`) to `top` round `ring`, a plinth storey, and on each
## side the windows its letter asks for: "w" windows, "k" windows with balconies, "s" windows over
## shop glass, "a" shop glass and balconies, "b" a blank wall, "f" a blank wall with a few small
## windows, "e" an end wall with three columns of windows, "-" nothing, not even the wall. A short `sides` repeats its last letter.
func _fk_mass(ring: PackedVector2Array, top: float, look: String, sides: String, base := 0.0, roof := FK_SLATE) -> void:
	var q: Array = FK_LOOKS[look]
	var wall: Color = q[0]
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var kind := sides[mini(i, sides.length() - 1)]
		if kind == "-":
			continue
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		kit_night("flats_warm", top)
		_mode = M_STONE
		if base <= 0.0:
			_wall(a, b, _g - 0.8, _g + float(q[9]), out, q[8] if kind != "b" and kind != "f" else wall)
			_wall(a, b, _g + float(q[9]), _g + top, out, wall)
		else:
			_wall(a, b, _g + base, _g + top, out, wall)
		_fk_side(w, top, q, kind, base)
	if roof.a > 0.0:
		_mode = M_STONE
		_cap(ring, _g + top, roof)


## The windows of one side `w` metres wide, on the current front.
func _fk_side(w: float, top: float, q: Array, kind: String, base: float) -> void:
	if kind == "b" or w < 1.6:
		return
	var hw: float = q[6]
	var h: float = q[7]
	if kind == "e":  # an end wall with two columns of windows near its far corner
		for k in int(q[4]):
			for u: float in [w * 0.2, w * 0.2 + 2.6, w * 0.62]:
				kit_casement(u, _g + float(q[2]) + float(q[3]) * k, h, hw, q[1], FK_GLASS, Bars.MULLION, true)
		return
	if kind == "f":
		for k in int(q[4]):
			var y := _g + float(q[2]) + float(q[3]) * k
			if y + h < _g + top - 0.4 and y > _g + base:
				for u: float in [w * 0.32, w * 0.32 + 2.2]:
					kit_casement(u, y, 1.0, 0.45, q[1], FK_GLASS, Bars.MULLION, false)
		return
	var n := maxi(1, roundi((w - 0.8) / float(q[5])))
	var bay := (w - 0.8) / n
	for k in int(q[4]):
		var y := _g + float(q[2]) + float(q[3]) * k
		if y < _g + base or y + h > _g + top - 0.3:
			continue
		for c in n:
			var u := 0.4 + bay * (c + 0.5)
			var out_here := (kind == "k" or kind == "a") and n > 2 and c % 3 == 1
			if out_here:
				kit_casement(u, y - 0.75, h + 0.75, hw + 0.25, q[1], FK_GLASS, Bars.MULLION, false)
				kit_balcony_run(u - minf(bay * 0.48, 1.7), u + minf(bay * 0.48, 1.7), y - 0.85,
						Rail.IRON if (q[10] as Color).v < 0.4 else Rail.SOLID, q[10], q[11], 1.1)
			else:
				kit_casement(u, y, h, hw, q[1], FK_GLASS, Bars.MULLION, true)
	if base <= 0.0 and (kind == "s" or kind == "a") and w > 4.0:
		kit_shop_band(0.6, w - 0.6, _g + 0.5, _g + float(q[9]) - 0.6, 3.4, FK_SHOP)


## A parapet with its coping round a flat roof, and `boxes` [u-fraction, v-fraction, size, height]
## of plant and chimneys inside the ring's bounds.
func _fk_flat(ring: PackedVector2Array, top: float, col: Color, height := 0.7) -> void:
	_mode = M_STONE
	_parapet(ring, _g + top, height, col)
	var inner := _ring_out(ring, -0.3)
	for i in ring.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, _g + top, _g + top + height, -_out(inner, a, b), col.darkened(0.15))
	_strip(inner, ring, _g + top + height, col.lightened(0.08))


func _fk_box(at: Vector2, along: Vector2, hu: float, hv: float, y0: float, y1: float, col: Color, top := Color(0, 0, 0, 0)) -> void:
	_o = at
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	_lbox(0.0, 0.0, hu, hv, _g + y0, _g + y1, col, M_STONE, top if top.a > 0.0 else col.darkened(0.1))


## A sheet roof leaning in from every side of `ring` by `inset` metres over `rise`, flat on top.
func _fk_hipped(ring: PackedVector2Array, y: float, inset: float, rise: float, col: Color, deck := Color(0, 0, 0, 0)) -> PackedVector2Array:
	var foot := _ring_out(ring, 0.3)
	var head := _ring_out(ring, -inset)
	_mode = M_STONE
	_ring_slab(ring, _g + y - 0.3, _g + y + 0.05, 0.35, col.darkened(0.2))
	_frustum(foot, _g + y + 0.05, head, _g + y + rise, col, deck if deck.a > 0.0 else col.darkened(0.05))
	return head


## Small dormers with white fronts along the current front's roof slope, `v` metres behind it.
func _fk_dormers(w: float, y: float, step: float, v: float, body: Color, face := FK_WHITE) -> void:
	var n := maxi(1, floori(w / step))
	var bay := w / n
	for k in n:
		var u := bay * (k + 0.5)
		_kbox(u - 0.62, u + 0.62, -v - 1.7, -v, _g + y, _g + y + 1.75, body)
		_kquad(u - 0.55, u + 0.55, _g + y + 0.1, _g + y + 1.65, -v + 0.03, face)
		_kquad(u - 0.38, u + 0.38, _g + y + 0.25, _g + y + 1.5, -v + 0.06, FK_GLASS, _lit(u, _g + y))


## A gabled sheet roof over a box: `at` its middle, u along the ridge.
func _fk_ridge(at: Vector2, along: Vector2, hu: float, hv: float, y: float, rise: float, wall: Color, roof: Color) -> void:
	_o = at
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	_gable(hu, -hu, 0.0, hv + 0.25, _g + y, rise, wall, roof)


# --- ul. Floriańska, north side ---

## Floriańska 6: a white block under a long barrel roof of grey sheet with a red gable, a lower
## white corner with a roof garden, the orange clinker block with cream balcony bands and a round
## corner, and the long curved white wing behind them round the court.
func _build_florianska_6(site: Dictionary) -> void:
	_fk_begin(site)
	var o := Vector2(611.8, -2040.4)
	var along := Vector2(0.8035, -0.5953)
	var at := func(u: float, v: float) -> Vector2: return o + along * u + Vector2(-along.y, along.x) * v
	var white: Color = FK_LOOKS["white"][0]
	# the low foot on the north side, a white five-storey corner with a roof garden at each end of it
	_fk_mass(PackedVector2Array([at.call(9.4, 0.2), at.call(42.0, 0.2), at.call(42.0, 6.4), at.call(9.4, 6.4)]), 6.4, "white", "s-b-")
	for u: float in [0.0, 41.8]:
		var corner := PackedVector2Array([at.call(u, 0.0), at.call(u + 9.0, 0.0), at.call(u + 9.0, 6.0), at.call(u, 6.0)])
		_fk_mass(corner, 19.4, "white", "bw-w")
		_fk_flat(corner, 19.4, white)
		for k in 4:
			_fk_box(at.call(u + 1.8 + 1.8 * k, 1.3 + 0.9 * (k % 2)), along, 0.8, 0.6, 19.4, 20.7 + 0.4 * (k % 2), Color("#5f7a3e"), Color("#7c9450"))
	# the long block under the barrel
	var block := PackedVector2Array([at.call(0.6, 6.0), at.call(50.6, 6.0), at.call(50.6, 19.4), at.call(0.6, 19.4)])
	_fk_mass(block, 20.0, "white", "wbwk", 0.0, Color(0, 0, 0, 0))
	_fk_barrel(at.call(0.4, 12.7), along, 50.3, 6.9, 20.0, 9.4)
	# the white link and the clinker block, a long teardrop in plan with a round corner on Floriańska
	var link := kit_ccw(_fk_ring([621.1, -2024.0, 627.1, -2013.8, 631.4, -2016.6, 628.4, -2026.4, 624.4, -2027.4]))
	_fk_mass(link, 19.6, "white", "w")
	_fk_flat(link, 19.6, white)
	var drop := _fk_ring([626.6, -2021.6, 628.2, -2014.6, 630.6, -2008.4, 633.6, -2002.4, 636.4, -1995.8, 638.6, -1993.2, 641.6, -1992.6, 644.2, -1994.8,
			645.2, -1998.8, 644.8, -2005.4, 643.0, -2012.6, 639.8, -2020.0, 635.6, -2025.2, 631.0, -2026.0])
	_fk_mass(drop, 24.6, "clinker", "wbbbwwwwwkwkww")
	_fk_flat(drop, 24.6, Color("#e4ddd0"))
	# its street side: windows in clinker piers between long cream balcony bands
	for i: int in [1, 2, 3]:
		var w := kit_front_out(drop[i], drop[i + 1], _out(drop, drop[i], drop[i + 1]))
		for k in 6:
			var y := _g + 4.8 + 2.95 * k
			for u: float in [w * 0.28, w * 0.72]:
				kit_casement(u, y - (0.7 if i == 2 else 0.0), 1.5 + (0.7 if i == 2 else 0.0), 0.8, FK_LOOKS["clinker"][1], FK_GLASS, Bars.MULLION, false)
			if i == 2:
				kit_balcony_run(0.1, w - 0.1, y - 0.85, Rail.SOLID, FK_LOOKS["clinker"][10], FK_LOOKS["clinker"][11], 1.3)
		kit_shop_band(0.3, w - 0.3, _g + 0.4, _g + 3.1, 2.6, FK_SHOP)
	# the low round turret at the end of the curved wing
	var turret := _circle(Vector2(653.6, -1991.2), 3.4, 12)
	_fk_mass(turret, 17.6, "clinker", "w")
	_fk_flat(turret, 17.6, Color("#e4ddd0"))
	_fk_box(Vector2(653.6, -1991.2), along, 1.5, 1.3, 17.6, 18.8, Color("#5f7a3e"), Color("#7c9450"))
	# the curved wing, from Kłopotowskiego round to Floriańska
	var curve := kit_ccw(_fk_ring([683.6, -2030.6, 675.4, -2022.0, 667.4, -2013.4, 662.2, -2002.6, 659.4, -1990.0, 648.6, -1994.0, 648.8, -2003.0,
			651.0, -2011.0, 654.4, -2018.6, 659.4, -2025.4, 665.4, -2031.4, 671.4, -2037.8, 674.4, -2040.6]))
	_fk_mass(curve, 20.4, "curve", "w")
	_fk_flat(curve, 20.4, FK_WHITE, 0.9)
	# the terrace wing on Kłopotowskiego that closes the court
	var terrace := kit_ccw(_fk_ring([662.6, -2057.4, 674.4, -2040.6, 669.0, -2036.6, 657.2, -2053.0]))
	_fk_mass(terrace, 11.6, "white", "w")
	_fk_flat(terrace, 11.6, white)
	_fk_box(Vector2(666.0, -2047.0), Vector2(0.57, -0.82), 3.6, 1.6, 11.6, 12.8, Color("#5f7a3e"), Color("#7c9450"))
	for p: Array in [[634.0, -2018.0, 24.6], [639.0, -2006.0, 24.6], [656.0, -2008.0, 20.4], [664.0, -2022.0, 20.4], [675.0, -2031.6, 20.4]]:
		_fk_box(Vector2(p[0], p[1]), Vector2(0.45, 0.89), 1.9, 1.0, p[2], p[2] + 1.9, Color("#b9b6ae"), FK_METAL)
		_fk_box(Vector2(p[0], p[1]) + Vector2(1.4, 2.6), Vector2(0.45, 0.89), 0.8, 0.8, p[2], p[2] + 1.2, Color("#8d8f90"))


## The barrel roof: sheet over a half ellipse, with standing seams as darker strips; the street
## gable half red, half white glazing bars.
func _fk_barrel(at: Vector2, along: Vector2, length: float, half: float, y: float, rise: float) -> void:
	_o = at
	_a = along.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var n := 10
	var pts: Array[Vector2] = []
	for k in n + 1:
		var t := PI * k / n
		pts.append(Vector2(-cos(t) * half, sin(t) * rise))
	var p3 := func(u: float, q: Vector2) -> Vector3:
		var w := _w(u, q.x)
		return Vector3(w.x, _g + y + q.y, w.y)
	var bays := 16
	for k in n:
		var q0 := pts[k]
		var q1 := pts[k + 1]
		var m := (q0 + q1) * 0.5
		var nrm := (Vector3(_b.x, 0.0, _b.y) * (m.x / (half * half)) + Vector3.UP * (m.y / (rise * rise))).normalized()
		_quad(p3.call(-0.3, q0), p3.call(length, q0), p3.call(length, q1), p3.call(-0.3, q1), nrm, FK_METAL)
		for s in bays:
			var u := length * (s + 0.5) / bays
			_quad(p3.call(u, q0 * 1.006), p3.call(u + 0.16, q0 * 1.006), p3.call(u + 0.16, q1 * 1.006), p3.call(u, q1 * 1.006), nrm,
					FK_METAL.darkened(0.22))
		# both gables
		for e: float in [0.0, length]:
			var out := -_a if e == 0.0 else _a
			var side := FK_WHITE if e > 0.0 or m.x < -0.5 else Color("#b23f33")
			_tri(p3.call(e, Vector2.ZERO), p3.call(e, q0), p3.call(e, q1), Vector3(out.x, 0.0, out.y), side,
					Vector2(0, y), Vector2(1, y), Vector2(1, y + 1.0), y + rise)
	# the gable's glazing and the white fin that parts it
	var c := _w(0.0, 0.0)
	kit_front_out(c - _b * half, c + _b * half, -_a)
	var mid := half
	for row in 2:
		kit_ribbon(mid - 4.6 + row, mid - 1.2, _g + y + 0.8 + 3.0 * row, 1.9, 1.1, Color("#6a4038"), FK_GLASS)
		kit_ribbon(mid + 1.2, mid + 4.6 - row, _g + y + 0.8 + 3.0 * row, 1.9, 1.1, Color("#6a4038"), FK_GLASS)
	_kbox(mid - 0.5, mid + 0.5, 0.0, 0.8, _g + 4.0, _g + y + rise - 0.6, FK_WHITE)


## Floriańska 8: the tall cream tenement alone on its corner, one long green sheet slope
## with little dormers, thin iron balconies, a brick-red ground floor and a blank grey west wall.
func _build_florianska_8(site: Dictionary) -> void:
	_fk_begin(site)
	var ring := _fk_ring([529.0, -2010.0, 562.5, -2004.4, 575.3, -2013.8, 571.0, -2019.6, 568.0, -2017.2, 546.9, -2021.3, 544.6, -2024.3])
	_fk_mass(ring, 21.0, "cream_tall", "awkwwwb", 0.0, Color(0, 0, 0, 0))
	var grey := Color("#9aa0a2")
	var w := kit_front_out(ring[6], ring[0], _out(ring, ring[6], ring[0]))
	_kquad(0.0, w, _g - 0.5, _g + 21.0, 0.02, grey)
	for k in 4:
		for u: float in [w * 0.4, w * 0.4 + 2.6]:
			kit_casement(u, _g + 5.2 + 3.6 * k, 1.1, 0.45, grey.lightened(0.3), FK_GLASS, Bars.MULLION, false)
	_fk_one_slope(ring, 21.0, 9.0, 6.4, FK_GREEN, grey)
	for i: int in [0, 1]:
		w = kit_front_out(ring[i], ring[i + 1], _out(ring, ring[i], ring[i + 1]))
		_kbox(0.0, w, 0.0, 0.4, _g + 20.7, _g + 21.0, FK_GREEN.darkened(0.2))
		_fk_dormers(w, 21.0, 3.7, 0.3, FK_GREEN.darkened(0.03))
	var axis := Vector2(0.986, 0.165)
	for t: float in [0.15, 0.5, 0.75]:
		_fk_box(Vector2(545.0, -2018.4).lerp(Vector2(564.0, -2014.6), t), axis, 1.3, 0.45, 26.8, 28.6, Color("#c4c2bc"), FK_SLATE)


## The one-sided roof of a tenement whose back was never built: from the street eaves at `y` (the ring's
## first two edges) one long slope up to `rise` over `run` metres, a flat strip behind it, and the walls
## carried up to it on the other sides.
func _fk_one_slope(ring: PackedVector2Array, y: float, run: float, rise: float, sheet: Color, wall: Color) -> void:
	_mode = M_STONE
	var ns := -_out(ring, ring[0], ring[1])
	var nc := -_out(ring, ring[1], ring[2])
	var at := func(p: Vector2) -> Vector3:
		return Vector3(p.x, _g + y + rise * minf(run, minf((p - ring[0]).dot(ns), (p - ring[1]).dot(nc))) / run, p.y)
	# the three planes: the street's slope, the corner's, the flat strip behind (each a cut of the ring)
	var hip := (ns - nc).normalized()
	for part: Array in [[[[ns, ring[0] + ns * run], [hip, ring[1]]], sheet], [[[nc, ring[1] + nc * run], [-hip, ring[1]]], sheet.darkened(0.04)],
			[[[-ns, ring[0] + ns * run], [-nc, ring[1] + nc * run]], FK_SLATE]]:
		var pieces: Array[PackedVector2Array] = [ring]
		for cut: Array in part[0]:
			var next: Array[PackedVector2Array] = []
			for piece in pieces:
				next.append_array(Geometry2D.intersect_polygons(piece, _fk_half(cut[0], cut[1])))
			pieces = next
		for piece in pieces:
			var tris := Geometry2D.triangulate_polygon(piece)
			for k in range(0, tris.size(), 3):
				var a: Vector3 = at.call(piece[tris[k]])
				var b: Vector3 = at.call(piece[tris[k + 1]])
				var c: Vector3 = at.call(piece[tris[k + 2]])
				var n := (b - a).cross(c - a)
				if n.length_squared() < 0.0001:
					continue
				n = n.normalized()
				_tri(a, b, c, n if n.y > 0.0 else -n, part[1], Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			for k in piece.size():
				_fk_rake(ring, at.call(piece[k]), at.call(piece[(k + 1) % piece.size()]), _g + y, wall)


## The wall between the eave line `y` and a roof edge a-b, where that edge lies on the house's outline.
func _fk_rake(ring: PackedVector2Array, a: Vector3, b: Vector3, y: float, col: Color) -> void:
	var m := Vector2(a.x + b.x, a.z + b.z) * 0.5
	for i in range(2, ring.size()):
		var p := ring[i]
		var q := ring[(i + 1) % ring.size()]
		if Geometry2D.get_closest_point_to_segment(m, p, q).distance_to(m) > 0.02 or maxf(a.y, b.y) < y + 0.05 or a.distance_to(b) < 0.02:
			continue
		var o := _out(ring, p, q)
		var n := Vector3(o.x, 0.0, o.y)
		var none := Vector2(-1, -1)
		a += n * 0.02
		b += n * 0.02
		if b.y > y + 0.05:
			_tri(Vector3(a.x, y, a.z), Vector3(b.x, y, b.z), b, n, col, none, none, none, -1.0, false)
		if a.y > y + 0.05:
			_tri(Vector3(a.x, y, a.z), b, a, n, col, none, none, none, -1.0, false)
		return


## The half plane of the points p with (p - at) . n <= 0, as a big square.
func _fk_half(n: Vector2, at: Vector2) -> PackedVector2Array:
	var t := Vector2(-n.y, n.x) * 200.0
	return PackedVector2Array([at - t, at + t, at + t - n * 200.0, at - t - n * 200.0])


## Floriańska 10 and 12: pale olive houses with grey sheet roofs, balconies over the shops, and the
## near-blank end wall that faces the cathedral square.
func _build_florianska_10(site: Dictionary) -> void:
	_fk_begin(site)
	# Floriańska 12: the long wing on the street and its yard wing
	var twelve := _fk_ring([468.3, -2020.6, 497.2, -2016.1, 498.4, -2022.6, 509.8, -2030.2, 506.2, -2035.4, 494.4, -2028.0, 473.0, -2032.6, 470.5, -2033.0])
	_fk_mass(twelve, 17.4, "olive", "abbwwwwf", 0.0, Color(0, 0, 0, 0))
	_fk_hipped(twelve, 17.4, 2.0, 1.5, FK_SLATE.lightened(0.12))
	# Floriańska 10, a storey lower with a dark red attic line
	var ten := _fk_ring([497.2, -2016.1, 526.1, -2011.1, 532.3, -2015.5, 517.8, -2035.5, 509.8, -2030.2, 520.0, -2018.4, 498.4, -2022.6])
	_fk_mass(ten, 14.4, "yard", "abwwwww", 0.0, Color(0, 0, 0, 0))
	_fk_hipped(ten, 14.4, 2.6, 1.7, FK_SLATE.lightened(0.05))
	kit_front_out(ten[0], ten[1], _out(ten, ten[0], ten[1]))
	_kbox(0.0, _front_w, 0.0, 0.3, _g + 13.7, _g + 14.1, Color("#7c3f36"))
	# a few dark hatches, and the chimneys where the two houses meet
	for h: Vector2 in [Vector2(477.0, -2025.4), Vector2(487.0, -2023.6), Vector2(512.0, -2017.2)]:
		var y := 18.9 if h.x < 498.0 else 16.1
		_fk_box(h, Vector2(0.986, -0.165), 0.7, 0.5, y - 0.6, y + 0.4, FK_SLATE.darkened(0.25))
	for h: Vector2 in [Vector2(495.4, -2018.8), Vector2(496.6, -2025.0), Vector2(521.0, -2015.0)]:
		_fk_box(h, Vector2(0.165, 0.986), 1.0, 0.4, 14.6, 20.4 if h.x < 498.0 else 17.8, Color("#dcdad2"), FK_SLATE)


## The slab on columns at Plac Weteranów: its outline (side 3, last point to first, looks at the square), and
## how far the ground floor stands back under it (m).
const WETERANOW_RING := [438.4, -2051.6, 446.6, -2057.8, 459.4, -2042.9, 450.4, -2036.3]
const WETERANOW_DEEP := 2.6
## Plac Weteranów 1863 roku: the white eleven-storey slab with its peach end on open columns, and the low
## glazed pavilion beside it.
func _build_weteranow_1(site: Dictionary) -> void:
	_fk_begin(site, false)
	var ring := _fk_ring(WETERANOW_RING)
	var peach := Color("#e2bfa8")
	_fk_mass(ring, 36.6, "tower", "wwbb", 3.7)
	_mode = M_STONE
	_soffit(ring, _g + 3.7, Color("#b9b4a8"))
	var core := _ring_out(ring, -WETERANOW_DEEP)
	_prism(core, _g - 0.8, _g + 3.7, Color("#6e7478"), Color(0, 0, 0, 0))
	_collide(core)   # under the slab the car drives in between the columns, as far as the core
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		for k in 4:
			var u := 0.4 + (w - 0.8) * k / 3.0
			_kbox(u - 0.3, u + 0.3, -0.9, -0.3, _g - 0.8, _g + 3.7, FK_WHITE)
			_collide(_rect(u, -0.6, 0.3, 0.3))
	# the front to the square: three columns of three-light windows, a thin peach edge at its south corner
	var w3 := kit_front_out(ring[3], ring[0], _out(ring, ring[3], ring[0]))
	var flip := _o.distance_to(ring[3]) > 1.0
	var strip := Vector2(w3 - 0.9, w3) if flip else Vector2(0.0, 0.9)
	_kquad(strip.x, strip.y, _g + 3.7, _g + 36.6, 0.03, peach)
	for k in 11:
		for c in 3:
			var u := 2.6 + c * 5.0 if flip else w3 - 2.6 - c * 5.0
			kit_ribbon(u - 1.5, u + 1.5, _g + 5.2 + 2.8 * k, 1.35, 1.0, FK_WHITE, FK_GLASS)
			_kquad(u - 1.5, u - 0.5, _g + 4.3 + 2.8 * k, _g + 5.1 + 2.8 * k, 0.05, peach.lightened(0.35))
	# the peach end wall
	var w2 := kit_front_out(ring[2], ring[3], _out(ring, ring[2], ring[3]))
	_kquad(0.0, w2, _g + 3.7, _g + 36.6, 0.03, peach)
	for k in 11:
		kit_casement(w2 * 0.5, _g + 5.4 + 2.8 * k, 1.25, 0.6, FK_WHITE, FK_GLASS, Bars.MULLION, false)
	_fk_flat(ring, 36.6, FK_LOOKS["tower"][0], 0.6)
	_fk_box(Vector2(448.6, -2047.2), Vector2(0.65, -0.76), 3.4, 1.6, 36.6, 38.8, Color("#cfcbc0"), FK_SLATE)
	# the pavilion
	var low := _fk_ring([446.2, -2025.0, 464.0, -2021.9, 465.6, -2032.1, 458.1, -2033.3, 457.1, -2041.2, 450.4, -2036.3, 447.0, -2033.9])
	_mode = M_STONE
	_prism(low, _g - 0.8, _g + 4.3, Color("#b7b5ac"), FK_SLATE.lightened(0.05))
	_collide(low)
	for i: int in [0, 5, 6]:
		var a := low[i]
		var b := low[(i + 1) % low.size()]
		var w := kit_front_out(a, b, _out(low, a, b))
		kit_shop_band(0.3, w - 0.3, _g + 0.5, _g + 3.3, 2.2, FK_SHOP)
	_fk_flat(low, 4.3, Color("#c9c7be"), 0.5)


## The courtyard blocks behind the tower: the peach slab with a blank white end, and the cream
## five-storey houses.
func _build_weteranow_tyl(site: Dictionary) -> void:
	_fk_begin(site)
	var slab := _fk_ring([463.6, -2069.0, 469.8, -2073.5, 489.1, -2046.1, 481.5, -2041.6])
	_fk_mass(slab, 27.2, "peach", "bkbk")
	_fk_flat(slab, 27.2, FK_WHITE, 0.6)
	kit_front_out(slab[2], slab[3], _out(slab, slab[2], slab[3]))
	_kquad(0.0, _front_w, _g - 0.5, _g + 27.2, 0.03, FK_WHITE)
	_fk_box(Vector2(476.0, -2058.0), Vector2(0.58, 0.81), 4.0, 1.5, 27.2, 29.4, Color("#cfcbc0"), FK_SLATE)
	for part: Array in [[[502.7, -2054.8, 504.9, -2049.6, 492.4, -2039.9, 487.5, -2045.0], 17.2, "yard"],
			[[509.7, -2059.5, 524.4, -2040.0, 512.8, -2032.1, 509.1, -2037.4, 517.8, -2043.4, 505.7, -2053.6], 17.2, "peach"],
			[[469.8, -2073.5, 489.0, -2087.0, 509.7, -2059.5, 489.3, -2045.8], 17.2, "yard"]]:
		var ring := _fk_ring(part[0])
		_fk_mass(ring, part[1], part[2], "k", 0.0, Color(0, 0, 0, 0))
		var c := _centre(ring)
		if (part[0] as Array).size() == 8:
			_fk_hipped(ring, part[1] + (0.03 if ring[0].x < 480.0 else 0.06), 2.4, 1.7, FK_SLATE)
		else:
			_fk_hipped(ring, part[1], 1.8, 1.4, FK_SLATE.lightened(0.06))
		_fk_box(c, Vector2(0.6, -0.8), 1.6, 0.5, 18.0, 20.4, Color("#d4cfc2"))


# --- ul. Floriańska, south side ---

## Floriańska 3A: the big cream square with an open court, dark plant all round its flat roof, and
## tall windows over an ochre arcaded ground floor.
func _build_florianska_3a(site: Dictionary) -> void:
	_fk_begin(site)
	var ring := _fk_ring([558.0, -1976.2, 591.2, -1970.6, 584.5, -1939.6, 552.5, -1945.4])
	var court := _fk_ring([565.4, -1966.0, 579.4, -1963.6, 576.6, -1950.6, 562.8, -1953.2])
	_fk_mass(ring, 19.8, "flor3a", "ssse", 0.0, Color(0, 0, 0, 0))
	_collide(ring)
	_mode = M_STONE
	_cap_holes(ring, [court], _g + 19.8, Color("#67645f"))
	_fk_court(court, 4.0, 19.8, FK_LOOKS["flor3a"])
	kit_cornice_ring(ring, _g + 19.5, Color("#e9e4d6"), 0.5, 0.6)
	_fk_flat(ring, 19.8, Color("#e9e4d6"), 0.9)
	_parapet(court, _g + 19.8, 0.7, Color("#e9e4d6"))
	# the plant round the roof
	var mid := _centre(ring)
	var axis := Vector2(0.986, 0.166)
	var side := Vector2(-0.166, 0.986)
	for k in 14:
		var t := k / 14.0 * TAU
		var s := maxf(absf(cos(t)), absf(sin(t)))
		var p := mid + (axis * cos(t) * 12.6 + side * sin(t) * 12.0) / s
		_fk_box(p, axis if k % 3 > 0 else side, 1.5 + 0.5 * (k % 3), 0.8 + 0.3 * (k % 2), 19.8, 20.9 + 0.4 * (k % 3),
				[Color("#6a6d70"), Color("#a3a6a8"), Color("#4f5356")][k % 3])


## A courtyard's inner walls with windows, its floor at y.
func _fk_court(court: PackedVector2Array, floor_y: float, top: float, q: Array) -> void:
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var out := -_out(court, a, b)
		_mode = M_STONE
		_wall(a, b, _g + floor_y, _g + top, out, (q[0] as Color).darkened(0.04))
		_fk_side(kit_front_out(a, b, out), top, q, "w", floor_y)
	_mode = M_STONE
	_cap(court, _g + floor_y, Color("#9a968c"))


## Floriańska 2A: the long two-storey palace on its wedge, cream with white frames under pale
## sheet roofs with brick chimneys.
func _build_florianska_2a(site: Dictionary) -> void:
	_fk_begin(site)
	var step := 0.0
	for part: Array in [
			[[664.1, -1986.3, 684.1, -1982.5, 686.6, -1995.2, 666.4, -1998.8], 5.8],
			[[684.1, -1982.5, 713.0, -1977.8, 717.2, -1982.8, 713.2, -1990.6, 698.2, -2010.8, 687.8, -2002.9, 701.4, -1993.0, 698.5, -1988.2, 686.6, -1995.2], 4.6],
			[[687.7, -2024.4, 698.2, -2010.8, 687.8, -2002.9, 677.4, -2016.7], 5.6]]:
		var ring := _fk_ring(part[0])
		_fk_mass(ring, 7.6, "palace", "w", 0.0, Color(0, 0, 0, 0))
		_mode = M_STONE
		_ring_slab(ring, _g + 4.0 + step, _g + 4.2 + step, 0.12, FK_WHITE)
		_fk_hipped(ring, 7.6 + step, part[1], 2.5, FK_METAL)
		step += 0.03   # the wings' eaves meet at the corners: never in one plane
	for p: Vector2 in [Vector2(672.0, -1991.0), Vector2(680.0, -1989.4), Vector2(694.0, -1984.6), Vector2(706.0, -1986.0), Vector2(700.0, -2003.0),
			Vector2(690.0, -2012.0)]:
		_fk_box(p, Vector2(0.98, 0.18), 0.6, 0.4, 8.6, 11.3, Color("#9a4a39"), Color("#c9c4ba"))


# --- ul. Kłopotowskiego ---

## Kłopotowskiego 36 and 38: the grey-cream tenement row with brown and slate mansards full of
## white dormers, bay by bay balconies over the shops.
func _build_klopotowskiego_36(site: Dictionary) -> void:
	_fk_begin(site)
	var brown := Color("#54403b")
	var street := _fk_ring([803.6, -1988.1, 839.1, -2011.9, 846.7, -2001.6, 811.8, -1978.0])
	_fk_mass(street, 18.4, "tenement", "abwb", 0.0, Color(0, 0, 0, 0))
	_fk_mansard(street, 18.4, brown, 0)
	var corner := _fk_ring([839.1, -2011.9, 865.8, -2030.0, 871.2, -2026.3, 883.3, -1999.1, 873.6, -1995.2, 862.6, -2014.4, 846.7, -2001.6])
	_fk_mass(corner, 17.2, "tenement", "aaawwwb", 0.0, Color(0, 0, 0, 0))
	_fk_mansard(corner, 17.2, FK_SLATE.darkened(0.12), 0)
	var back := _fk_ring([854.5, -1992.2, 862.2, -1982.3, 829.2, -1957.0, 821.0, -1966.9])
	_fk_mass(back, 17.4, "yard", "bwbw", 0.0, Color(0, 0, 0, 0))
	_fk_hipped(back, 17.4, 4.6, 2.4, FK_SLATE.darkened(0.05))
	for t: float in [0.15, 0.38, 0.62, 0.85]:
		_fk_box(Vector2(808.0, -1984.0).lerp(Vector2(842.0, -2006.8), t), Vector2(0.83, -0.56), 0.5, 1.7, 21.4, 24.0, Color("#d9d5cb"))
		_fk_box(Vector2(826.0, -1962.6).lerp(Vector2(857.0, -1986.6), t), Vector2(0.79, -0.61), 0.5, 1.2, 19.0, 21.6, Color("#c9b6a0"))


## A steep mansard storey with white dormers on side `front` of the ring, a flat dark deck over it.
func _fk_mansard(ring: PackedVector2Array, y: float, col: Color, front: int) -> void:
	var head := _fk_hipped(ring, y, 1.1, 3.0, col)
	_mode = M_STONE
	_frustum(head, _g + y + 3.0, _ring_out(head, -3.6), _g + y + 4.0, FK_SLATE, FK_SLATE.darkened(0.05))
	for i: int in [front, front + 1, front + 2]:
		if i == front or ring.size() > 4:
			var w := kit_front_out(ring[i], ring[i + 1], _out(ring, ring[i], ring[i + 1]))
			_fk_dormers(w, y + 0.5, 2.7, 0.3, col)


## The old school yard on ul. Kłopotowskiego: cream wings with curved gables under blue-grey sheet
## roofs, a round stair turret, a pyramid-roofed corner, and the plain street houses beside them.
func _build_klopotowskiego_school(site: Dictionary) -> void:
	_fk_begin(site)
	var none := Color(0, 0, 0, 0)
	var sheet := Color("#8f9dab")
	var d := Vector2(0.8, -0.6)
	var x := Vector2(0.6, 0.8)
	# the long back wing and its cross gable to the street
	var wing := _fk_ring([721.0, -2041.4, 728.6, -2042.2, 757.3, -2063.6, 750.4, -2073.0, 723.3, -2052.8, 717.4, -2047.2])
	_fk_mass(wing, 13.4, "school", "w", 0.0, none)
	_fk_ridge(Vector2(738.6, -2057.0), d, 20.6, 6.2, 13.4, 6.4, FK_LOOKS["school"][0], sheet)
	kit_front_out(Vector2(728.6, -2042.2), Vector2(757.3, -2063.6), x)
	_fk_dormers(_front_w, 14.0, 4.2, 1.0, sheet.darkened(0.08))
	kit_front_out(Vector2(723.3, -2052.8), Vector2(750.4, -2073.0), -x)
	_fk_dormers(_front_w, 14.0, 4.2, 1.0, sheet.darkened(0.08))
	_fk_school_gable(Vector2(716.9, -2046.9), Vector2(722.1, -2039.6), 13.4, 6.6, sheet, 9.0)
	# the front wing with its broad curved gable over seven little windows
	var front := _fk_ring([713.8, -2029.1, 720.5, -2020.3, 728.7, -2026.5, 722.0, -2035.3])
	_fk_mass(front, 10.6, "school", "w", 0.0, none)
	_fk_school_gable(Vector2(713.8, -2029.1), Vector2(720.5, -2020.3), 10.6, 5.4, sheet, 9.6)
	# the pyramid-roofed corner and the stair turret
	var corner := _fk_ring([721.4, -2036.2, 728.7, -2026.5, 736.2, -2032.0, 728.6, -2042.2, 722.1, -2038.9])
	_fk_mass(corner, 12.4, "school", "w", 0.0, none)
	_mode = M_STONE
	_frustum(_ring_out(corner, 0.4), _g + 12.4, _ring_out(corner, -2.6), _g + 17.8, sheet.darkened(0.08), sheet)
	var turret := _circle(Vector2(717.4, -2033.4), 2.3, 10)
	_fk_mass(turret, 11.2, "school", "w", 0.0, none)
	_mode = M_STONE
	_frustum(_circle(Vector2(717.4, -2033.4), 2.7, 10), _g + 11.2, _circle(Vector2(717.4, -2033.4), 0.1, 10), _g + 14.4, sheet.lightened(0.05))
	# the low gate house and the street houses to the north
	var gate := _fk_ring([704.6, -2041.2, 713.8, -2029.1, 716.6, -2031.2, 707.7, -2043.5])
	_fk_mass(gate, 4.3, "school", "w", 0.0, FK_SLATE)
	var house := _fk_ring([708.5, -2053.6, 712.9, -2047.4, 714.4, -2045.2, 721.6, -2051.5, 716.1, -2059.0])
	_fk_mass(house, 14.2, "yard", "bwbww", 0.0, none)
	_fk_hipped(house, 14.2, 2.0, 1.4, FK_SLATE.lightened(0.06))
	var north := _fk_ring([686.4, -2065.2, 699.8, -2047.7, 709.9, -2054.6, 696.7, -2072.1])
	_fk_mass(north, 17.4, "tenement", "aw", 0.0, none)
	_fk_hipped(north, 17.4, 4.4, 1.8, FK_METAL)
	for q: Array in [[714.0, -2053.6, 15.2], [694.0, -2062.0, 18.6], [701.0, -2055.4, 18.6]]:
		_fk_box(Vector2(q[0], q[1]), d, 0.6, 0.9, q[2], q[2] + 2.0, Color("#d4cfc2"))


## A curved parapet gable on the wall from a to b (its base at y, `rise` high), with an oculus and
## a row of small windows, and the ridge roof of `deep` metres behind it.
func _fk_school_gable(a: Vector2, b: Vector2, y: float, rise: float, roof: Color, deep: float) -> void:
	var out := Vector2(-0.8, 0.6)
	var w := kit_front_out(a, b, out)
	var wall: Color = FK_LOOKS["school"][0]
	var m := w * 0.5
	var steps := [[m, 0.0], [m * 0.86, 0.26], [m * 0.6, 0.42], [m * 0.52, 0.74], [m * 0.24, 1.0]]
	for k in steps.size() - 1:
		var h0: float = steps[k][0]
		var h1: float = steps[k + 1][0]
		var y0 := _g + y + rise * float(steps[k][1])
		var y1 := _g + y + rise * float(steps[k + 1][1])
		for front: bool in [true, false]:
			var v := 0.15 if front else -0.25
			_ktri(m - h0, y0, m + h0, y0, m + h1, y1, v, wall, M_STONE, front)
			_ktri(m - h0, y0, m + h1, y1, m - h1, y1, v, wall, M_STONE, front)
		for sd: float in [-1.0, 1.0]:
			_kdiag(m + sd * h0, y0, m + sd * h1, y1, 0.12, 0.18, wall.lightened(0.25))
	_kquad(m - 0.5, m + 0.5, _g + y + rise * 0.56, _g + y + rise * 0.74, 0.18, FK_GLASS)
	for k in 7:
		var u := m + (k - 3) * m * 0.17
		_kquad(u - 0.28, u + 0.28, _g + y + 0.2, _g + y + 1.5, 0.18, FK_GLASS, _lit(u, _g + y))
	_fk_ridge((a + b) * 0.5 - out * (deep * 0.5 + 0.2), out, deep * 0.5, m - 0.2, y, rise * 0.82, wall, roof)


## The low old houses in front of Hotel Hit: cream walls, pale hipped sheet roofs.
func _build_klopotowskiego_manor(site: Dictionary) -> void:
	_fk_begin(site)
	var sheet := Color("#94a2ab")
	var manor := _fk_ring([786.0, -2018.0, 794.0, -2007.8, 809.9, -2018.1, 802.5, -2029.2])
	_fk_mass(manor, 7.6, "palace", "w", 0.0, Color(0, 0, 0, 0))
	_fk_hipped(manor, 7.6, 5.6, 4.0, sheet)
	var side := _fk_ring([781.0, -2025.8, 786.0, -2018.2, 792.2, -2022.4, 782.0, -2037.6, 775.7, -2033.7])
	_fk_mass(side, 7.2, "palace", "w", 0.0, Color(0, 0, 0, 0))
	_fk_hipped(side, 7.2, 2.8, 2.4, sheet.darkened(0.06))
	var low := _fk_ring([781.8, -2037.8, 792.2, -2022.4, 797.5, -2025.9, 793.2, -2032.4, 798.1, -2035.6, 791.9, -2044.8])
	_fk_mass(low, 4.2, "palace", "b", 0.0, sheet.darkened(0.12))
	kit_front_out(manor[3], manor[0], _out(manor, manor[3], manor[0]))
	_fk_dormers(_front_w, 8.1, 4.4, 0.8, sheet)
	_fk_box(Vector2(797.0, -2018.0), Vector2(0.83, -0.55), 0.6, 0.6, 9.6, 13.0, Color("#d8d2c4"))
	_fk_box(Vector2(785.0, -2028.0), Vector2(0.83, -0.55), 0.5, 0.5, 8.0, 10.8, Color("#a5503c"))


## Hotel Hit: a plain cream cube, its whole west wall blank, a light well in the pale sheet roof.
func _build_hotel_hit(site: Dictionary) -> void:
	_fk_begin(site)
	var ring := _fk_ring([791.5, -2045.4, 813.2, -2060.2, 832.6, -2032.1, 810.5, -2017.5])
	var well := _fk_ring([806.4, -2046.2, 812.6, -2050.4, 819.0, -2041.0, 812.8, -2036.8])
	_fk_mass(ring, 23.0, "hit", "bwsb", 0.0, Color(0, 0, 0, 0))
	_mode = M_STONE
	var roof := Color("#cfccc0")
	_cap_holes(ring, [well], _g + 23.0, roof)
	_fk_court(well, 6.0, 23.0, FK_LOOKS["hit"])
	_ring_slab(ring, _g + 22.7, _g + 23.1, 0.15, Color("#8f9293"))
	_ring_slab(kit_ccw(well), _g + 23.0, _g + 23.4, 0.25, Color("#a9a89f"))
	_fk_box(Vector2(824.0, -2036.0), Vector2(0.57, -0.82), 1.6, 1.2, 23.0, 25.2, Color("#c3beb0"), FK_SLATE)
	_fk_box(Vector2(803.0, -2033.6), Vector2(0.57, -0.82), 0.6, 2.4, 23.0, 23.8, Color("#8f9293"))
	kit_front_out(ring[2], ring[3], _out(ring, ring[2], ring[3]))
	kit_letters("HOTEL", _front_w * 0.5, _g + 3.0, 1.1, Color("#b8402f"), M_LAMP)


## The Praski hospital's emergency wing: a long grey-white five-storey bar of ribbon windows with a
## dark strip at each end, a flat pale roof with rows of rooflights.
func _build_sor_praski(site: Dictionary) -> void:
	_fk_begin(site)
	var ring := _fk_ring([280.5, -1947.8, 295.4, -1928.9, 245.0, -1890.6, 226.4, -1905.6])
	var q: Array = FK_LOOKS["sor"]
	_fk_mass(ring, 17.4, "sor", "bbbb")
	_collide(ring)   # the walls stand clear of the mapped outline's jogs
	for i in 4:
		var w := kit_front_out(ring[i], ring[(i + 1) % 4], _out(ring, ring[i], ring[(i + 1) % 4]))
		kit_night("office_rows", 17.4)
		if i == 0 or i == 2:
			for k in 5:
				kit_ribbon(w * 0.2, w * 0.8, _g + 1.4 + 3.3 * k, 1.6, 1.6, q[1], FK_GLASS)
			continue
		_kquad(0.8, 2.6, _g + 0.6, _g + 16.8, 0.05, Color("#4a5055"))
		_kquad(w - 2.6, w - 0.8, _g + 0.6, _g + 16.8, 0.05, Color("#4a5055"))
		for k in 5:
			kit_ribbon(3.4, w - 3.4, _g + 1.4 + 3.3 * k, 1.6, 1.7, q[1], FK_GLASS)
	_fk_flat(ring, 17.4, FK_WHITE, 0.7)
	var along := (ring[2] - ring[1]).normalized()
	for k in 12:
		_fk_box(ring[1].lerp(ring[2], (k + 0.7) / 12.6) - along.orthogonal() * (7.5 if k % 2 == 0 else 14.0), along, 0.7, 1.1, 17.4, 18.2,
				Color("#c9cccd"), Color("#8fa3ae"))
	var tail := _fk_ring([229.0, -1905.0, 245.0, -1891.8, 255.3, -1875.5, 242.4, -1867.4, 228.0, -1876.6, 219.0, -1886.8])
	_fk_mass(tail, 14.0, "sor", "w")
	_collide(tail)
	_fk_flat(tail, 14.0, FK_WHITE, 0.6)


## The stretch u0 to u1 measured from a front's near corner, on a front `w` m wide whose u runs from the
## other corner when `flip`.
static func _fk_span(u0: float, u1: float, w: float, flip: bool) -> Vector2:
	return Vector2(w - u1, w - u0) if flip else Vector2(u0, u1)


## Centrum Praha's corner to the crossing, its south corner, and how far from the first the stone grid
## starts: the corner before it is glass.
const CP_CORNER := Vector2(769.3, -1962.2)
const CP_SOUTH := Vector2(796.6, -1930.6)
const CP_GRID_AT := 6.6
## Centrum Praha: the old Praga department store after its rebuild. A glass corner tower to the
## crossing, on ul. Targowa's side a pale stone grid of paired windows over two glass storeys with a
## loggia storey on top, on Kłopotowskiego the kept 1960s relief frame hung in dark glass, and a
## white attic block set back on the roof.
func _build_centrum_praha(site: Dictionary) -> void:
	_fk_begin(site)
	var c := CP_CORNER
	var south := CP_SOUTH
	var north := Vector2(803.6, -1988.1)
	var far := Vector2(829.2, -1957.0)
	var ring := PackedVector2Array([c, north, far, south])
	var glass := Color("#80959a")
	var dark := Color("#5d6d73")
	var frame := Color("#8d9698")
	_fk_mass(ring, 24.4, "sor", "bbbb", 0.0, Color("#7d8182"))
	_fk_flat(ring, 24.4, Color("#c3c3bd"), 0.5)
	kit_night("office_rows", 24.4)
	# Kłopotowskiego: dark glass with the relief frame proud of it
	var w := kit_front_out(c, north, _out(ring, c, north))
	var flip := _o.distance_to(c) > 1.0
	kit_curtain(0.2, w - 0.2, _g + 0.3, _g + 24.2, 2.2, 3.45, glass, dark, frame)
	var s: Vector2 = _fk_span(9.0, 37.0, w, flip)
	var stone := Color("#cdc8bb")
	_kbox(s.x, s.y, 0.0, 0.5, _g + 3.6, _g + 17.8, stone.darkened(0.35))
	_kbox(s.x, s.y, 0.0, 1.6, _g + 3.6, _g + 5.6, stone)
	_kbox(s.x, s.y, 0.0, 1.6, _g + 17.0, _g + 17.8, stone)
	_kbox(s.x, s.y, 0.0, 1.5, _g + 13.7, _g + 14.3, stone)
	for k in 6:
		var u := lerpf(s.x + 0.35, s.y - 0.35, k / 5.0)
		_kbox(u - 0.35, u + 0.35, 0.0, 1.6, _g + 5.6, _g + 17.0, stone)
	for k in 5:
		var u0 := lerpf(s.x + 0.35, s.y - 0.35, k / 5.0) + 0.5
		var u1 := lerpf(s.x + 0.35, s.y - 0.35, (k + 1) / 5.0) - 0.5
		_kquad(u0, u1, _g + 14.4, _g + 16.9, 0.55, FK_GLASS, _lit(u0, _g + 14.4))
		for r in 4:
			var u := lerpf(u0, u1, (r + 0.5) / 4.0)
			_kbox(u - 0.28, u + 0.28, 0.5, 1.15, _g + 6.4, _g + 13.7, stone.lightened(0.06))
	for k in 5:
		var t: Vector2 = _fk_span(11.0 + 5.4 * k, 11.3 + 5.4 * k, w, flip)
		_kbox(t.x, t.y, 0.0, 0.5, _g + 17.8, _g + 24.0, FK_WHITE)
	# ul. Kłopotowskiego's crossing side: the glass corner, then the stone grid
	w = kit_front_out(south, c, _out(ring, south, c))
	flip = _o.distance_to(c) > 1.0
	kit_curtain(0.2, w - 0.2, _g + 3.5, _g + 24.2, 2.3, 3.45, glass, dark, frame)
	s = _fk_span(CP_GRID_AT, w, w, flip)
	var cream := FK_STONE
	_kbox(s.x, s.y, 0.0, 0.9, _g + 7.6, _g + 8.6, cream)
	var bays := 6
	var bay := (s.y - s.x) / bays
	for k in bays + 1:
		var u := s.x + bay * k
		_kbox(maxf(u - 0.45, s.x), minf(u + 0.45, s.y), 0.0, 0.9, _g + 8.6, _g + 24.6, cream)
	for r in 4:
		var y := _g + 8.6 + 3.05 * r
		_kbox(s.x, s.y, 0.0, 0.84, y + 2.35, y + 3.05, cream)
		if r == 3:
			break
		for k in bays:
			var u := s.x + bay * (k + 0.5)
			_kbox(u - 0.3, u + 0.3, 0.0, 0.8, y, y + 2.4, cream)
			for q: float in [-1.0, 1.0]:
				_kbox(u + q * 1.3 - 0.12, u + q * 1.3 + 0.12, 0.0, 0.7, y, y + 2.4, cream)
	_kbox(s.x, s.y, 0.0, 0.9, _g + 24.0, _g + 24.9, cream)
	for k in bays:
		var u0 := s.x + bay * k + 0.45
		_kquad(u0, u0 + bay - 0.9, _g + 20.6, _g + 21.7, 0.6, Color("#6b3a38"))
	# the glass corner tower's white floor lines and the shop glow at the foot
	kit_shop_band(0.4, w - 0.4, _g + 0.5, _g + 3.4, 4.0, FK_SHOP)
	# the set-back attic
	var attic := PackedVector2Array([c.lerp(far, 0.13), north.lerp(south, 0.17), far.lerp(c, 0.12), south.lerp(north, 0.15)])
	_mode = M_STONE
	_prism(attic, _g + 24.4, _g + 29.6, Color("#d6d7d6"), Color("#85898b"))
	_fk_flat(attic, 29.6, Color("#d6d7d6"), 0.4)
	for p: Vector2 in [attic[0].lerp(attic[2], 0.35), attic[1].lerp(attic[3], 0.3), attic[0].lerp(attic[2], 0.7)]:
		_fk_box(p, south - c, 2.4, 1.3, 29.6, 31.4, Color("#b9bcbd"), Color("#9aa0a3"))
