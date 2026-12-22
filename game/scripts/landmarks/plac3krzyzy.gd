extends "res://scripts/landmarks/shared.gd"
## Plac Trzech Krzyży: Aigner's rotunda and the three crosses on the south island.


## St Alexander's church (Kościół Świętego Aleksandra; Chrystian Piotr Aigner's rotunda of
## 1818-1825 in the middle of Plac Trzech Krzyży, given towers in the 1890s, burnt in 1944 and
## rebuilt in Aigner's form without them). Rebuilt 2026-11-13 from Mapillary photos (refs/aleksander,
## never shipped), F's photos (top-50 T23) and the GUGiK LoD2 heights (eaves 13.8 m, upper drum 18.9 m, dome 25.7 m).
## Spec docs/landmarks/specs/aleksander.md. White plaster, copper-flashed cornices, a green copper dome:
## - a stepped stone podium round the whole church;
## - a tall blank lower drum (no windows) with a string course and a dentilled cornice in line
##   with the porticoes' entablature, then a plain set-back band;
## - a lower, set-back upper drum where round-headed windows alternate with blind arched niches,
##   its own cornice, a plain attic ring and the low dome with a small cross on top (no lantern);
## - a portico of six Corinthian columns on each end of the long axis (one more column on each
##   side behind the corner ones), a pediment with a cross, a cella front with a big door and two
##   side doors, small windows in the cella block's sides, and steps down to the square.
## Frame: origin at the rotunda's centre, u along the long axis to the north (Nowy Świat), +v east.
const ALEKS := Vector2(-110.8, 541.7)
const ALEKS_AXIS := Vector2(-0.232, -0.973)
const ALEKS_R := 11.3            ## the lower drum (a circle fitted to the outline's arcs)
const ALEKS_UP_R := 10.2         ## the upper drum
const ALEKS_HALF := 6.4          ## the porticoes' half width (the outline)
const ALEKS_ENDS := [18.0, -17.4]
const ALEKS_PODIUM := 0.8        ## the podium's top above the street
const ALEKS_FLOOR := 1.4         ## the porticoes' floor
const ALEKS_WALL := Color("#f1f0eb")    ## white plaster (F's photos: white, not cream)
const ALEKS_TRIM := Color("#faf9f5")    ## cornices, columns, surrounds
const ALEKS_NICHE := Color("#dedcd4")   ## the blind niches' shade
const ALEKS_BASE := PAL_PALE_CONCRETE    ## the plinth band
const ALEKS_LEDGE := Color("#7aa892")   ## the copper flashing on the cornices' tops (the aerial)
const ALEKS_STEP := PAL_GREY_STONE    ## granite steps and podium
const ALEKS_COPPER := PAL_PATINA_COPPER  ## the dome's green copper
const ALEKS_ROOF := Color("#5f8a76")    ## the porticoes' copper roofs
const ALEKS_DARK := PAL_GLASS_DARK
const ALEKS_DOOR := PAL_OAK
const ALEKS_IRON := PAL_IRON    ## the crosses (they read dark against the sky)
## The dome over the attic: [radius, height above the street] (LoD2: apex 25.7 m).
const ALEKS_DOME := [[9.6, 20.0], [9.1, 20.9], [8.0, 21.9], [6.4, 22.9], [4.5, 23.8], [2.4, 24.6], [0.7, 25.0]]
## A portico's column spots across it (v) and the return columns' setback from the front.
const ALEKS_COLS := [-5.75, -3.45, -1.15, 1.15, 3.45, 5.75]
const ALEKS_RETURN := 2.3


## The raised forecourt in front of the church's south portico (Street View, Aug 2026: F's photo of 20 Dec):
## a paved level about 0.8 m over the square that joins the portico's flight, its front edge one line
## from end to end: a thick pale parapet block with a small iron grille panel, a broad flight of steps
## in the middle, a second block at the other end, and a short flight beside each block. Big oval stone
## planters stand on the lower square. Local frame of `_build_aleksander` (u north, v east).
const ALEKS_FRONT_U := -35.6      ## the level's front edge (the steps' foot)
const ALEKS_LEVEL_END_U := -19.2  ## where the portico's own flight starts
const ALEKS_LEVEL_HV := 9.4       ## half width of the level, over the outer steps
const ALEKS_LEVEL_H := 0.8
const ALEKS_BLOCK_V := 7.3        ## each block's middle, east and west of the axis
const ALEKS_BLOCK_HU := 2.4
const ALEKS_BLOCK_HV := 2.0
const ALEKS_BLOCK_H := 1.7        ## the parapet's top over the square (0.9 over the level)
const ALEKS_PLANTERS := [Vector2(-38.6, 0.0), Vector2(-38.2, -5.5), Vector2(-38.2, 5.5), Vector2(-37.8, -12.5), Vector2(-37.8, 12.5)]


func _aleks_blocks(g: float) -> void:
	_mode = M_STONE
	var stone := ALEKS_STEP.lightened(0.04)
	var level := g + ALEKS_LEVEL_H
	var paved_u := ALEKS_FRONT_U + 2.5  # behind the broad flight
	var mid_u := (paved_u + ALEKS_LEVEL_END_U) * 0.5
	var hu := (ALEKS_LEVEL_END_U - paved_u) * 0.5
	# the raised paving, joining the portico's flight
	_lbox(mid_u, 0.0, hu, ALEKS_LEVEL_HV, g - 0.3, level, stone, M_STONE, stone.lightened(0.07))
	# the broad flight between the blocks: five low steps up from the square
	var gap := ALEKS_BLOCK_V - ALEKS_BLOCK_HV
	for k in 5:
		var rise := ALEKS_LEVEL_H * float(k + 1) / 5.0
		_lbox(ALEKS_FRONT_U + 0.25 + 0.5 * float(k), 0.0, 0.25, gap, g - 0.3, g + rise, stone, M_STONE, stone.lightened(0.08))
	for side: float in [-1.0, 1.0]:
		var cv := side * ALEKS_BLOCK_V
		var bu := ALEKS_FRONT_U + ALEKS_BLOCK_HU
		var top := g + ALEKS_BLOCK_H
		# the parapet block: solid pale stone, a plinth band, a flat coping
		_lbox(bu, cv, ALEKS_BLOCK_HU, ALEKS_BLOCK_HV, g - 0.3, top, stone, M_STONE, stone.lightened(0.12))
		_lbox(bu, cv, ALEKS_BLOCK_HU + 0.12, ALEKS_BLOCK_HV + 0.12, top - 0.12, top + 0.08, stone.lightened(0.1), M_STONE, stone.lightened(0.16))
		_lbox(bu, cv, ALEKS_BLOCK_HU + 0.08, ALEKS_BLOCK_HV + 0.08, g, g + 0.35, stone.darkened(0.1), M_STONE)
		# the iron grille: a small panel between two piers, on the face towards the broad steps
		var fv := cv - side * (ALEKS_BLOCK_HV + 0.04)
		for end: float in [-1.0, 1.0]:
			_lbox(bu + end * 1.1, fv, 0.14, 0.1, g + 0.4, top - 0.15, stone.lightened(0.05), M_STONE, stone.lightened(0.12))
		_lbox(bu, fv + side * 0.02, 1.0, 0.03, g + 0.5, top - 0.3, PAL_GLASS_DARK, M_STONE)
		for k in 7:
			var gu := bu - 0.9 + float(k) * 0.3
			_lbox(gu, fv, 0.02, 0.03, g + 0.5, top - 0.3, ALEKS_IRON, M_STONE, ALEKS_IRON)
			if k % 2 == 0:
				_lbox(gu, fv, 0.12, 0.03, g + 0.85, g + 0.92, ALEKS_IRON, M_STONE, ALEKS_IRON)
		# the short flight beside the block, on the outer side, four steps up to the level
		for k in 4:
			var rise := ALEKS_LEVEL_H * float(k + 1) / 5.0
			_lbox(bu, cv + side * (ALEKS_BLOCK_HV + 0.3 + 0.4 * float(3 - k)), ALEKS_BLOCK_HU - 0.5, 0.2, g - 0.3, g + rise, stone, M_STONE, stone.lightened(0.08))
	# the big oval planters on the square: a stone tub with greenery
	for pt: Vector2 in ALEKS_PLANTERS:
		var ring := PackedVector2Array()
		for k in 12:
			var ang := TAU * float(k) / 12.0
			ring.append(_w(pt.x + cos(ang) * 0.7, pt.y + sin(ang) * 1.25))
		_prism(ring, g - 0.2, g + 0.7, stone.darkened(0.06), Color("#4f6b3c"), M_STONE, M_STONE)


func _find_aleksander() -> void:
	var outline := _landmark("Kościół Świętego Aleksandra")
	if outline.size() >= 3:
		_add_site("aleksander", [outline])
		if not sites.is_empty() and sites[-1]["key"] == "aleksander":
			sites[-1]["ring"] = outline


## A ring of n points round the rotunda, turned with the long axis: face k's middle sits at the
## local angle k * TAU / n from u (so faces line up with the porticoes and the windows).
func _aleks_ring(r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		var ang := TAU * (k + 0.5) / n
		out.append(ALEKS + (_a * cos(ang) + _b * sin(ang)) * r)
	return out


func _build_aleksander(_site: Dictionary) -> void:
	_o = ALEKS
	_a = ALEKS_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	var c := ALEKS
	var r := ALEKS_R
	var ru := ALEKS_UP_R
	_g = _ground_under(_circle(c, r, 8))
	var g := _g
	var none := Color(0, 0, 0, 0)
	var p := g + ALEKS_PODIUM
	var fl := g + ALEKS_FLOOR
	kit_night("public_dark")
	_flood = false
	var face_c := cos(PI / 24.0)  # a 24-gon's face distance over its vertex radius
	_mode = M_STONE
	# the podium: a step all round, then the platform the church stands on
	_prism(_aleks_ring(r + 2.3, 24), g - 0.5, g + 0.4, ALEKS_STEP, ALEKS_STEP.lightened(0.04), M_STONE, M_STONE)
	_prism(_aleks_ring(r + 1.4, 24), g + 0.4, p, ALEKS_STEP, ALEKS_STEP.lightened(0.07), M_STONE, M_STONE)
	# the lower drum: a plinth band, the blank wall, a string course, the dentilled cornice in two
	# tiers, then the plain set-back band and its cap
	_prism(_aleks_ring(r + 0.15, 24), p - 0.1, p + 0.9, ALEKS_BASE, none, M_STONE)
	kit_flood(FLOOD_CREAM)
	_prism(_aleks_ring(r, 24), p + 0.9, g + 11.0, ALEKS_WALL, none, M_STONE)
	# The small plinth vents are dark grilles, clear of the porticoes.
	_mode = pack_pane(1, 0.99, 0.75)
	for k in 24:
		if k % 12 <= 2 or k % 12 >= 10:
			continue
		var va := TAU * k / 24.0
		var vo := _a * cos(va) + _b * sin(va)
		var vt := Vector2(vo.y, -vo.x)
		var vp := c + vo * ((r + 0.15) * face_c + 0.03)
		for dt: float in [-0.6, 0.6]:
			_wall(vp + vt * (dt - 0.18), vp + vt * (dt + 0.18), p + 0.3, p + 0.66, vo, ALEKS_DARK)
	_mode = M_STONE
	_prism(_aleks_ring(r + 0.08, 24), g + 9.7, g + 9.95, ALEKS_TRIM, none, M_STONE)
	_prism(_aleks_ring(r + 0.25, 24), g + 11.0, g + 11.4, ALEKS_TRIM, none, M_STONE)
	_prism(_aleks_ring(r + 0.55, 24), g + 11.4, g + 11.9, ALEKS_TRIM, ALEKS_LEDGE, M_STONE, M_STONE)
	_prism(_aleks_ring(r - 0.3, 24), g + 11.9, g + 13.6, ALEKS_WALL, none, M_STONE)
	_prism(_aleks_ring(r - 0.15, 24), g + 13.6, g + 13.8, ALEKS_TRIM, ALEKS_LEDGE, M_STONE, M_STONE)
	# the upper drum, its cornice and the plain attic ring
	_prism(_aleks_ring(ru, 24), g + 13.8, g + 18.0, ALEKS_WALL, none, M_STONE)
	_prism(_aleks_ring(ru + 0.45, 24), g + 18.0, g + 18.9, ALEKS_TRIM, ALEKS_LEDGE, M_STONE, M_STONE)
	_prism(_aleks_ring(ru - 0.6, 24), g + 18.9, g + 20.0, ALEKS_WALL, none, M_STONE)
	# round-headed windows on the even faces, blind niches on the odd ones; none on the axis,
	# where the pediments stand in front of the upper drum
	for k in 24:
		if k % 12 == 0:
			continue
		var ang := TAU * k / 24.0
		var out := _a * cos(ang) + _b * sin(ang)
		var along := Vector2(out.y, -out.x)
		var at := c + out * (ru * face_c)
		if k % 2 == 0:
			_arch_panel(at, along, out, 1.0, g + 14.4, g + 16.3, ALEKS_TRIM, 0.04, M_STONE)
			_arch_panel(at, along, out, 0.72, g + 14.6, g + 16.3, ALEKS_DARK, 0.08, _lit(k, g + 14.6))
		else:
			_arch_panel(at, along, out, 0.8, g + 14.5, g + 16.3, ALEKS_NICHE, 0.04, M_STONE)
	# The copper slopes catch a soft wash. The cap and iron cross stay in shadow.
	kit_flood(FLOOD_SOFT)
	_mode = M_STONE
	for k in ALEKS_DOME.size() - 1:
		var da: Array = ALEKS_DOME[k]
		var db: Array = ALEKS_DOME[k + 1]
		var col := ALEKS_COPPER.lerp(ALEKS_COPPER.lightened(0.15), float(k) / ALEKS_DOME.size())
		var top := ALEKS_COPPER.lightened(0.15) if k == ALEKS_DOME.size() - 2 else none
		_frustum(_aleks_ring(da[0], 24), g + float(da[1]), _aleks_ring(db[0], 24), g + float(db[1]), col, top)
	_flood = false
	_prism(_circle(c, 0.35, 6), g + 24.9, g + 25.6, ALEKS_IRON, ALEKS_IRON, M_STONE, M_STONE)
	_lbox(0.0, 0.0, 0.09, 0.09, g + 25.6, g + 28.2, ALEKS_IRON, M_STONE, ALEKS_IRON)
	_lbox(0.0, 0.0, 0.09, 0.6, g + 27.2, g + 27.42, ALEKS_IRON, M_STONE, ALEKS_IRON)
	# the two porticoes
	var ring := _aleks_ring(r + 2.3, 24)
	for end: float in ALEKS_ENDS:
		var sgn := signf(end)
		var face := absf(end)
		var back := face - 4.8           # the cella front
		var root := r - 1.5              # where the cella block meets the drum
		var hv := ALEKS_HALF
		_flood = false
		# the cella front's doors first, so its wall stays whole behind them
		var du := sgn * (back + 0.08)
		_mode = M_STONE
		_wall(_w(du, sgn * 1.75), _w(du, -sgn * 1.75), fl, fl + 6.6, _a * sgn, ALEKS_TRIM)
		_wall(_w(du + sgn * 0.04, sgn * 1.3), _w(du + sgn * 0.04, -sgn * 1.3), fl, fl + 5.9, _a * sgn, ALEKS_DOOR)
		for dv: float in [-4.6, 4.6]:
			_wall(_w(du, dv + sgn * 0.6), _w(du, dv - sgn * 0.6), fl, fl + 3.2, _a * sgn, ALEKS_DOOR)
		# A small transom and the lower side glass can show warm interior light in the evening.
		_mode = _lit(du, fl + 2.7)
		_wall(_w(du + sgn * 0.06, 0.80), _w(du + sgn * 0.06, -0.80),
				fl + 4.85, fl + 5.43, _a * sgn, ALEKS_DARK)
		# Small windows, two up, in the cella block's side walls.
		for side: float in [-1.0, 1.0]:
			var sv := side * (hv - 0.3 + 0.06)
			var su := sgn * (back - 1.4)
			for wy: float in [3.6, 7.0]:
				_mode = _lit(su + side, g + wy)
				_wall(_w(su - 0.35, sv), _w(su + 0.35, sv), g + wy, g + wy + 1.1, _b * side, ALEKS_DARK)
		_mode = M_STONE
		# the cella block, the floor and the steps down to the square
		_lbox(sgn * (root + back) * 0.5, 0.0, (back - root) * 0.5, hv - 0.3, p - 0.2, g + 9.9, ALEKS_WALL, M_STONE)
		# the south portico has a broad flight in front; the north one (the ground falls toward
		# Nowy Świat) stands on a white base wall with a flight down each side (F's photos)
		var front := sgn < 0.0
		var reach := 1.8 if front else 0.3
		_lbox(sgn * (back + face + 0.3) * 0.5, 0.0, (face + 0.3 - back) * 0.5, hv + 0.3, g - 0.5, fl,
				ALEKS_STEP if front else ALEKS_WALL, M_STONE, ALEKS_STEP.lightened(0.08))
		var flight := [[0.3, 0.8, 1.0], [0.8, 1.3, 0.6], [1.3, 1.8, 0.25]]
		for st: Array in flight:
			var s0 := float(st[0])
			var s1 := float(st[1])
			if front:
				_lbox(sgn * (face + (s0 + s1) * 0.5), 0.0, (s1 - s0) * 0.5, hv + 0.3, g - 0.5, g + float(st[2]), ALEKS_STEP, M_STONE, ALEKS_STEP.lightened(0.05))
			else:
				for side: float in [-1.0, 1.0]:
					_lbox(sgn * (face - 1.6), side * (hv + 0.3 + (s0 + s1) * 0.5 - 0.3), 1.9, (s1 - s0) * 0.5,
							g - 0.5, g + float(st[2]), ALEKS_STEP, M_STONE, ALEKS_STEP.lightened(0.05))
		# The rows of exposed shafts and the pediments carry the bright warm wash.
		kit_flood(FLOOD_WARM)
		# The antae at the cella front's corners, then six columns and the side returns.
		for side: float in [-1.0, 1.0]:
			_lbox(sgn * (back + 0.2), side * 5.75, 0.2, 0.45, fl, g + 9.9, ALEKS_TRIM, M_STONE)
		for v: float in ALEKS_COLS:
			kit_column(sgn * (face - 0.75), v, fl, g + 9.9, ALEKS_TRIM, 0.46, Order.CORINTHIAN)
		for v: float in [ALEKS_COLS[0], ALEKS_COLS[-1]]:
			kit_column(sgn * (face - 0.75 - ALEKS_RETURN), v, fl, g + 9.9, ALEKS_TRIM, 0.46, Order.CORINTHIAN)
		# the entablature (architrave and frieze, then the cornice), the pediment and its cross
		var e0 := root
		var e1 := face + 0.05
		_lbox(sgn * (e0 + e1) * 0.5, 0.0, (e1 - e0) * 0.5, hv + 0.05, g + 9.9, g + 11.2, ALEKS_TRIM, M_STONE)
		_lbox(sgn * (e0 + e1 + 0.25) * 0.5, 0.0, (e1 + 0.25 - e0) * 0.5, hv + 0.3, g + 11.2, g + 11.9, ALEKS_TRIM, M_STONE, ALEKS_TRIM.darkened(0.1))
		# the pediment roof stops against a plain block over the cella's back, as high as the band
		_gable(sgn * (face + 0.2), sgn * (root + 1.6), 0.0, hv + 0.3, g + 11.9, 3.3, ALEKS_WALL, ALEKS_ROOF, true)
		_flood = false
		_lbox(sgn * (root + 0.8), 0.0, 0.8, hv - 1.2, g + 11.9, g + 13.8, ALEKS_WALL, M_STONE, ALEKS_LEDGE)
		_lbox(sgn * (face + 0.05), 0.0, 0.08, 0.08, g + 15.2, g + 16.9, ALEKS_IRON, M_STONE, ALEKS_IRON)
		_lbox(sgn * (face + 0.05), 0.0, 0.08, 0.45, g + 16.2, g + 16.38, ALEKS_IRON, M_STONE, ALEKS_IRON)
		var arm := _rect(sgn * (root + face + reach) * 0.5, 0.0, (face + reach - root) * 0.5, hv + (0.3 if front else 1.8))
		var merged := Geometry2D.merge_polygons(ring, arm)
		if not merged.is_empty():
			ring = _largest(merged)
	# The two stone parapet blocks south of the church and the forecourt's planters (Street View,
	# Aug 2026). They replace the two mapped U-shaped wall lines removed in road_objects.json.
	_aleks_blocks(g)
	_collide(_rect((ALEKS_FRONT_U + ALEKS_LEVEL_END_U) * 0.5, 0.0, (ALEKS_LEVEL_END_U - ALEKS_FRONT_U) * 0.5, ALEKS_LEVEL_HV))
	_collide(ring)


## The north edge of the planted island, opposite the church steps. The west anchor is
## the heritage register point. The east anchor is read from the opposite 3D orbits.
const PTK_COLUMNS := [Vector2(-96.6, 632.7), Vector2(-82.5, 630.1)]
const PTK_NEPOMUK := Vector2(-87.81, 641.86)  # OSM artwork node 11519953554
const PTK_CROSS_GRANITE := Color("#a47f75")
const PTK_NEPOMUK_STONE := PAL_SANDSTONE


func _find_plac3krzyzy_monuments() -> void:
	var feet: Array[PackedVector2Array] = []
	for at: Vector2 in PTK_COLUMNS:
		feet.append(_circle(at, 1.09, 8))
	_add_site("plac3krzyzy_crosses", feet)
	_add_site("nepomuk", [_circle(PTK_NEPOMUK, 1.57, 8)])


func _build_plac3krzyzy_crosses(site: Dictionary) -> void:
	kit_night("public_dark")
	_a = (PTK_COLUMNS[1] - PTK_COLUMNS[0]).normalized()
	_b = Vector2(-_a.y, _a.x)
	for i in PTK_COLUMNS.size():
		_o = PTK_COLUMNS[i]
		_g = _ground_under(site["zone"][i])
		var stone := PTK_CROSS_GRANITE
		var crown_drop := 0.35 * i
		var trim := stone.darkened(0.14)
		_mode = M_STONE
		kit_flood(FLOOD_SOFT)
		_lbox(0, 0, 0.75, 0.75, _g - 0.24, _g + 0.24, trim, M_STONE, trim)
		_frustum(_rect(0, 0, 0.64, 0.64), _g + 0.24, _rect(0, 0, 0.53, 0.53), _g + 1.24, stone)
		_lbox(0, 0, 0.66, 0.66, _g + 1.24, _g + 1.45, trim, M_STONE, trim)
		kit_column(0, 0, _g + 1.45, _g + 5.81 - crown_drop, stone, 0.29)
		_frustum(_rect(0, 0, 0.406, 0.406), _g + 5.81 - crown_drop, _rect(0, 0, 0.20, 0.20),
				_g + 6.0 - crown_drop, trim, trim)
		_mode = M_GOLD
		_frustum(_circle(_o, 0.10, 8), _g + 6.0 - crown_drop, _circle(_o, 0.17, 8), _g + 6.14 - crown_drop, PAL_GOLD)
		_frustum(_circle(_o, 0.17, 8), _g + 6.14 - crown_drop, _circle(_o, 0.07, 8), _g + 6.28 - crown_drop, PAL_GOLD, PAL_GOLD)
		_lbox(0, 0, 0.040, 0.035, _g + 6.28 - crown_drop, _g + 7.03 - crown_drop, PAL_GOLD, M_GOLD, PAL_GOLD)
		for u: float in [-0.155, 0.155]:
			_lbox(u, 0, 0.115, 0.032, _g + 6.73 - crown_drop, _g + 6.81 - crown_drop, PAL_GOLD, M_GOLD, PAL_GOLD)
		_collide(_rect(0, 0, 0.75, 0.75))
	_mode = M_STONE


func _build_nepomuk(site: Dictionary) -> void:
	kit_night("public_dark")
	_o = PTK_NEPOMUK
	_a = ALEKS_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(site["zone"][0])
	var base := PAL_WARM_GRANITE
	var trim := PAL_CREAM_STONE
	kit_flood(FLOOD_SOFT)
	_mode = M_STONE
	_lbox(0, 0, 1.10, 1.10, _g - 0.26, _g + 0.18, base, M_STONE, base)
	_lbox(0, 0, 0.94, 0.94, _g + 0.18, _g + 0.42, base, M_STONE, base)
	_lbox(0, 0, 0.78, 0.78, _g + 0.42, _g + 0.59, trim, M_STONE, trim)
	_frustum(_rect(0, 0, 0.68, 0.68), _g + 0.59, _rect(0, 0, 0.59, 0.59), _g + 0.95, base)
	_frustum(_rect(0, 0, 0.59, 0.59), _g + 0.95, _rect(0, 0, 0.57, 0.57), _g + 2.56, trim)
	_frustum(_rect(0, 0, 0.57, 0.57), _g + 2.56, _rect(0, 0, 0.74, 0.74), _g + 2.76, trim)
	_lbox(0, 0, 0.75, 0.75, _g + 2.76, _g + 2.91, base, M_STONE, trim)
	_ptk_cartouches()
	kit_flood(FLOOD_CREAM)
	_ptk_figure(_g + 2.91)
	_collide(_rect(0, 0, 1.10, 1.10))


## Shallow shield reliefs on the four faces of the sandstone pedestal.
func _ptk_cartouches() -> void:
	var shield := [Vector2(-0.23, 0.20), Vector2(0.23, 0.20), Vector2(0.19, -0.09),
			Vector2(0.0, -0.26), Vector2(-0.19, -0.09)]
	for side in 4:
		var facing := _a.rotated(side * PI * 0.5)
		var along := facing.rotated(PI * 0.5)
		var at := _o + facing * 0.59
		var middle := Vector3(at.x, _g + 1.83, at.y) + Vector3(facing.x, 0, facing.y) * 0.045
		var normal := Vector3(facing.x, 0, facing.y)
		for i in shield.size():
			var left: Vector2 = shield[i]
			var right: Vector2 = shield[(i + 1) % shield.size()]
			var a := at + along * left.x
			var b := at + along * right.x
			_tri(middle, Vector3(a.x, middle.y + left.y, a.y),
					Vector3(b.x, middle.y + right.y, b.y), normal, PAL_WARM_GRANITE,
					Vector2(0.25, middle.y - _g), Vector2(0, middle.y + left.y - _g),
					Vector2(0.5, middle.y + right.y - _g), 2.56, false)


## Concave folds in plan change their offset as the figure turns from foot to shoulder.
func _ptk_figure_ring(u: float, v: float, depth: float, width: float, pleat := 1.0) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for i in 12:
		var ang := i * TAU / 12.0
		var fold := 1.0 if i % 2 == 0 else pleat
		ring.append(_w(u + cos(ang) * depth * fold, v + sin(ang) * width * fold))
	return ring


func _ptk_figure(y: float) -> void:
	var stone := PTK_NEPOMUK_STONE
	var hem := _ptk_figure_ring(0.00, -0.05, 0.32, 0.47, 0.86)
	var knee := _ptk_figure_ring(0.06, 0.02, 0.29, 0.42, 0.86)
	var waist := _ptk_figure_ring(0.00, 0.10, 0.23, 0.32, 0.86)
	var shoulder := _ptk_figure_ring(0.04, 0.11, 0.24, 0.39, 0.86)
	var collar := _ptk_figure_ring(0.06, 0.16, 0.11, 0.14)
	_frustum(hem, y, knee, y + 0.42, stone)
	_frustum(knee, y + 0.42, waist, y + 0.97, stone)
	_frustum(waist, y + 0.97, shoulder, y + 1.43, stone.darkened(0.07))
	_frustum(shoulder, y + 1.43, collar, y + 1.54, stone.darkened(0.07))
	_frustum(collar, y + 1.54, _ptk_figure_ring(0.10, 0.20, 0.15, 0.15), y + 1.66, stone)
	_frustum(_ptk_figure_ring(0.10, 0.20, 0.15, 0.15), y + 1.66,
			_ptk_figure_ring(0.07, 0.22, 0.17, 0.17), y + 1.80, stone)
	_frustum(_ptk_figure_ring(0.07, 0.22, 0.17, 0.17), y + 1.80,
			_ptk_figure_ring(0.03, 0.23, 0.10, 0.10), y + 1.94, stone.darkened(0.10), stone)
	# Both sleeves return to the tilted crucifix. Use the sleeves' ends as the hands.
	_beam(_ptk_point(0.10, -0.17, y + 1.39), _ptk_point(0.30, -0.25, y + 1.12), 0.21, stone)
	_beam(_ptk_point(0.30, -0.25, y + 1.12), _ptk_point(0.43, -0.03, y + 1.15), 0.16, stone)
	_beam(_ptk_point(0.08, 0.39, y + 1.37), _ptk_point(0.28, 0.43, y + 1.13), 0.20, stone)
	_beam(_ptk_point(0.28, 0.43, y + 1.13), _ptk_point(0.42, 0.30, y + 1.48), 0.15, stone)
	_beam(_ptk_point(0.42, -0.30, y + 0.96), _ptk_point(0.42, 0.51, y + 1.70), 0.105, stone.darkened(0.20))
	_beam(_ptk_point(0.42, 0.11, y + 1.67), _ptk_point(0.42, 0.45, y + 1.32), 0.085, stone.darkened(0.20))
	_ptk_halo(y + 1.75)


func _ptk_point(u: float, v: float, y: float) -> Vector3:
	var at := _w(u, v)
	return Vector3(at.x, y, at.y)


## The upper arc of the aureole and its five small gilt stars.
func _ptk_halo(y: float) -> void:
	var last := _ptk_point(-0.07, 0.47, y)
	for i in range(1, 9):
		var angle := float(i) * PI / 8.0
		var at := _ptk_point(-0.07, 0.21 + cos(angle) * 0.26, y + sin(angle) * 0.29)
		_beam(last, at, 0.025, PAL_GOLD, true, M_GOLD)
		last = at
	for i in 5:
		var angle := (float(i) + 1.0) * PI / 6.0
		var v := 0.21 + cos(angle) * 0.26
		var h := y + sin(angle) * 0.29
		_beam(_ptk_point(-0.07, v, h - 0.04), _ptk_point(-0.07, v, h + 0.055), 0.027, PAL_GOLD, true, M_GOLD)
		_beam(_ptk_point(-0.07, v - 0.046, h), _ptk_point(-0.07, v + 0.046, h), 0.025, PAL_GOLD, true, M_GOLD)
	# The supporting pin connects the open aureole to the back of the head.
	_beam(_ptk_point(0.04, 0.21, y + 0.10), _ptk_point(-0.07, 0.21, y + 0.29),
			0.023, PAL_GOLD, true, M_GOLD)
