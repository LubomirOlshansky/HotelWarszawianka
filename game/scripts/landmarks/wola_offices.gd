extends "res://scripts/landmarks/shared.gd"
## Row 215. Two Wola office blocks built over their named replacement zones.
## The reference volumes and heights are in concept_tower.md and kolmex_prime.md.

const CONCEPT_WALL := Color("#4b606e")
const CONCEPT_ROOF := Color("#757974")
const CONCEPT_PLANT := Color("#b4b9ba")
const CONCEPT_SILVER := Color("#c0c9cc")
const CONCEPT_FRAME := Color("#343c42")
const KAROLKOWA_WALL := Color("#526b72")
const KAROLKOWA_TERRACE := Color("#687148")
const KAROLKOWA_BRICK := Color("#8b5140")
const KAROLKOWA_FRAME := Color("#bbc4c4")
const KOLMEX_WALL := Color("#697f8c")
const KOLMEX_STONE := Color("#8e604d")
const KOLMEX_RETURN := Color("#9ba8aa")
const KOLMEX_ROOF := Color("#9da3a3")
const KOLMEX_FRAME := Color("#bcc4c4")
const PRIME_WALL := Color("#4c606e")
const PRIME_PLINTH := Color("#898e91")
const PRIME_CROWN := Color("#a1a8ad")
const PRIME_DECK := Color("#9b8075")
const PRIME_GRID := Color("#bec3c5")
const PRIME_FRAME := Color("#353f46")
const OFFICE_LOBBY := Color("#a59073")


func _find_wola_offices() -> void:
	var concept := _landmark("Concept Tower")
	var park := _landmark("Karolkowa Business Park")
	if concept.size() >= 3 and park.size() >= 3:
		_add_site("concept_tower", [concept, park])

	var kolmex := _landmark("Kolmex")
	var prime := _landmark("Prime Corporate Center")
	if kolmex.size() < 3 or prime.size() < 3:
		return
	var kolmex_parts := _parts_in(kolmex, func(b: Dictionary) -> bool:
		return is_equal_approx(float(b["h"]), 24.1))
	var prime_parts := _parts_in(prime, func(b: Dictionary) -> bool:
		return float(b["h"]) in [30.0, 85.0, 96.0])
	# Both city paths must have the footprint parts before replacing the original shells.
	if kolmex_parts.size() != 1 or prime_parts.size() != 3:
		return
	_add_site("kolmex_prime", [kolmex, prime])
	sites[-1]["kolmex_upper"] = _pts(kolmex_parts[0]["p"])
	sites[-1]["prime_parts"] = prime_parts


func _build_concept_tower(site: Dictionary) -> void:
	_mode = M_STONE
	_g = _ground_under(site["zone"][0])
	var origin := Vector2(-3157.3, 178.4)
	var axis := Vector2(0.963, -0.2695)
	kit_front(origin, origin + axis)
	var foot := _lpoly([[0.0, 0.0], [6.0, 0.0], [6.0, -0.35], [31.5, -0.35],
			[31.5, 0.1], [37.35, 0.1], [36.9, 20.8], [-1.2, 17.45]])
	var top := foot.duplicate()
	top[2] = _w(6.0, -2.25)
	top[3] = _w(31.5, -2.25)
	var entrance := _ring_out(foot, -0.7)
	_prism(entrance, _g - 1.2, _g + 4.3, CONCEPT_WALL.darkened(0.28), Color.TRANSPARENT)
	_soffit(foot, _g + 4.3, CONCEPT_WALL.darkened(0.18))
	_mode = M_SKIN + float(S_DARK) / 16.0
	_frustum(foot, _g + 4.3, top, _g + 55.5, CONCEPT_WALL)
	_mode = M_STONE
	_cap(top, _g + 55.5, CONCEPT_ROOF)
	_ring_slab(_ring_out(top, -0.45), _g + 55.5, _g + 56.1, 0.5, CONCEPT_PLANT)
	_collide(entrance)

	# The largest plant house runs north–south. Its shorter shoulder leaves the roof well visible.
	_lbox(10.5, 8.4, 2.8, 5.25, _g + 55.5, _g + 59.8, CONCEPT_PLANT)
	_lbox(7.1, 5.25, 0.6, 2.1, _g + 55.5, _g + 59.8, CONCEPT_PLANT)
	_lbox(22.8, 13.9, 5.1, 3.0, _g + 55.5, _g + 55.62, CONCEPT_WALL.darkened(0.35))
	_lbox(22.8, 13.9, 3.8, 1.1, _g + 55.62, _g + 56.65, CONCEPT_WALL)
	_lbox(28.7, 12.5, 0.72, 5.6, _g + 55.5, _g + 57.45, CONCEPT_PLANT)
	_lbox(33.1, 15.7, 1.85, 1.6, _g + 55.5, _g + 56.9, CONCEPT_PLANT)
	_lbox(18.8, 7.35, 1.3, 1.45, _g + 55.5, _g + 56.8, CONCEPT_PLANT)
	_lbox(33.8, 5.1, 1.55, 1.0, _g + 55.5, _g + 56.5, CONCEPT_PLANT)
	var beacon := _w(10.5, 7.0)
	kit_aviation([Vector3(beacon.x, _g + 60.075, beacon.y)], 0.55)
	_concept_tower_fronts(foot, top, entrance)

	kit_front(origin, origin + axis)
	_g = _ground_under(site["zone"][1])
	_build_karolkowa_massing()


func _concept_tower_fronts(foot: PackedVector2Array, top: PackedVector2Array,
		entrance: PackedVector2Array) -> void:
	# The street glass moves outward 1.9 m along the height of the main face.
	for level in 4:
		var y := 4.65 + 3.66 * level
		var t := (y + 3.36 - 4.3) / 51.2
		var w := kit_front_out(foot[2].lerp(top[2], t), foot[3].lerp(top[3], t),
				_out(foot, foot[2], foot[3]))
		kit_night("office_rows", 55.5)
		_office_curtains(w, y, y + 3.36, 1, [0.75, 1, 1, 1, 1, 1, 1, 0.75],
				CONCEPT_FRAME, CONCEPT_WALL.darkened(0.25))
	for edge in [5, 7]:
		var w := _office_edge(foot, edge)
		kit_night("office_rows", 55.5)
		var rhythm := [1, 1, 1, 1, 1, 1, -0.5] if edge == 7 else [-0.5, 1, 1, 1, 1, 1, 1]
		_office_ribbons(w, 5.3, 14, 3.58, 1.95, rhythm, CONCEPT_SILVER,
				CONCEPT_WALL.darkened(0.39))
		for level in 14:
			var y := _g + 7.39 + 3.58 * level
			kit_lesenes(0.18, w - 0.18, y, y + 0.79, 1, CONCEPT_SILVER, w - 0.36)
	var width := _office_edge(foot, 6)
	kit_night("office_rows", 55.5)
	_office_curtains(width, 4.65, 19.15, 4, [1, 1, 0.8, -0.65, 0.8, 1, 1],
			CONCEPT_FRAME, CONCEPT_WALL)
	width = _office_edge(entrance, 2)
	kit_lobby(width * 0.28, width * 0.76, 3.45, OFFICE_LOBBY)
	kit_letters("CONTOUR", width * 0.52, _g + 3.60, 0.43, CONCEPT_SILVER)
	width = _office_edge(entrance, 7)
	kit_lobby(width * 0.14, width * 0.64, 3.45, OFFICE_LOBBY)


func _build_karolkowa_massing() -> void:
	var origin := _o
	var axis := _a
	var deck := _lpoly([[0.6, 18.1], [40.8, 22.0], [33.4, 104.0], [21.8, 103.0],
			[20.7, 112.8], [-10.5, 110.7]])
	_prism(deck, _g - 1.2, _g + 25.9, KAROLKOWA_WALL, CONCEPT_ROOF)
	_collide(deck)
	var garden := _lpoly([[2.0, 21.5], [38.0, 25.0], [31.0, 101.0], [19.5, 100.0],
			[18.8, 109.5], [-8.0, 107.8]])
	_prism(garden, _g + 25.9, _g + 26.05, KAROLKOWA_TERRACE, KAROLKOWA_TERRACE)
	var annex := _lpoly([[-10.45, 110.5], [5.4, 111.75], [3.3, 133.7], [-12.6, 132.2]])
	_prism(annex, _g - 1.2, _g + 11.1, KAROLKOWA_BRICK.darkened(0.18), CONCEPT_ROOF)
	_collide(annex)

	for wing: Rect2 in [Rect2(3.8, 35.0, 29.4, 26.8), Rect2(0.0, 74.0, 29.2, 24.0)]:
		var roof := _lrect(wing)
		var setback := _lrect(wing.grow(-2.4))
		_prism(roof, _g + 25.9, _g + 40.7, KAROLKOWA_WALL.darkened(0.08), CONCEPT_ROOF)
		_prism(setback, _g + 40.7, _g + 44.4, KAROLKOWA_WALL, CONCEPT_ROOF.darkened(0.13))
		_karolkowa_upper(roof, setback)
		kit_front(origin, origin + axis)
	_karolkowa_deck_fronts(deck)
	kit_front(origin, origin + axis)

	# The brick gabled factory frontage lies along the west edge of the long office body.
	# Align the short ridge roofs to that edge instead of the corner tower's street frame.
	var from := _w(-1.0, 18.2)
	var to := _w(-12.1, 111.0)
	var south := (to - from).normalized()
	kit_front(from, from + Vector2(south.y, -south.x))
	var brick := _lrect(Rect2(0.0, 12.0, 2.4, 69.0))
	kit_flood(FLOOD_WARM)
	_prism(brick, _g - 1.2, _g + 5.6, KAROLKOWA_BRICK, Color.TRANSPARENT)
	_collide(brick)
	for centre: float in [23.5, 46.5, 69.5]:
		_gable(0.0, 2.4, centre, 11.5, _g + 5.6, 2.4,
				KAROLKOWA_BRICK, CONCEPT_ROOF.darkened(0.24))
	_flood = false
	var width := _office_edge(brick, 3)
	kit_night("office_rows", 8.0)
	for u: float in kit_rhythm(0.6, width - 0.6, [1, 1, 1, 1, -0.45, 1, -0.45, 1, 1, 1, 1]):
		if absf(u - width * 0.5) < 2.5:
			kit_lobby(u - 2.7, u + 2.7, 3.55, OFFICE_LOBBY)
		else:
			kit_shopfront(u, _g + 0.18, _g + 3.15, 2.20, CONCEPT_FRAME,
					KAROLKOWA_WALL.darkened(0.24), KAROLKOWA_BRICK.darkened(0.18))
	kit_letters("BRICK YARD", width * 0.5, _g + 4.18, 0.62, KAROLKOWA_FRAME)


func _karolkowa_deck_fronts(deck: PackedVector2Array) -> void:
	for edge in [0, 1, 4, 5]:
		var width := _office_edge(deck, edge)
		kit_night("office_rows", 25.9)
		var rhythm := [1, 1, 1, -0.5, 1, 1, 1]
		if edge == 5:
			rhythm = [1, 1, 1, 1, -0.35, 1, 1, 1, 1, -0.35, 1, 1, 1, 1]
		elif edge == 1:
			rhythm = [1, 1, 1, 1, 1, -0.5, 1, 1, 1, 1, 1]
		var bottom := 8.1 if edge == 5 else 4.25
		_office_curtains(width, bottom, 25.5, 5 if edge == 5 else 6, rhythm,
				KAROLKOWA_FRAME.darkened(0.25), KAROLKOWA_WALL.darkened(0.19))
		if edge == 1:
			kit_lobby(width * 0.28, width * 0.40, 3.65, OFFICE_LOBBY)
			kit_shade(width * 0.28, width * 0.40, _g + 4.12, 0.34, KAROLKOWA_WALL)


func _karolkowa_upper(wing: PackedVector2Array, setback: PackedVector2Array) -> void:
	for edge in wing.size():
		var width := _office_edge(wing, edge)
		kit_night("office_rows", 40.7)
		_office_curtains(width, 26.2, 40.4, 4, [1, 1, 1, -0.35, 1, 1, 1],
				KAROLKOWA_FRAME.darkened(0.24), KAROLKOWA_WALL.darkened(0.24))
		width = _office_edge(setback, edge)
		kit_night("office_rows", 44.4)
		kit_ribbon(0.6, width - 0.6, _g + 41.5, 2.0, width / 5.0,
				KAROLKOWA_FRAME.darkened(0.25), KAROLKOWA_WALL.darkened(0.25))


func _build_kolmex_prime(site: Dictionary) -> void:
	_mode = M_STONE
	var kolmex: PackedVector2Array = site["zone"][0]
	_g = _ground_under(kolmex)
	_prism(kit_ccw(kolmex), _g - 1.2, _g + 4.3, KOLMEX_STONE, Color.TRANSPARENT)
	_prism(kit_ccw(kolmex), _g + 4.3, _g + 29.6, KOLMEX_RETURN, KOLMEX_ROOF)
	_collide(kolmex)
	_prism(kit_ccw(site["kolmex_upper"]), _g + 29.6, _g + 34.5, KOLMEX_WALL, CONCEPT_ROOF)

	var origin := Vector2(-2827.5, -4.3)
	kit_front(origin, origin + Vector2(0.966, -0.259))
	_lbox(8.5, 18.2, 2.8, 5.6, _g + 34.5, _g + 36.0, KOLMEX_ROOF)
	_lbox(11.1, 36.5, 2.3, 1.4, _g + 34.5, _g + 35.45, KOLMEX_ROOF)
	_lbox(38.0, 41.1, 6.5, 2.2, _g + 34.5, _g + 35.6, KOLMEX_ROOF.darkened(0.16))
	_lbox(31.5, 19.0, 4.0, 2.2, _g + 29.6, _g + 30.55, KOLMEX_ROOF.darkened(0.10))
	_kolmex_fronts(kolmex)

	_g = _ground_under(site["zone"][1])
	for part: Dictionary in site["prime_parts"]:
		var ring := kit_ccw(_pts(part["p"]))
		var height := float(part["h"])
		if height >= 96.0:
			_prism(ring, _g + 85.0, _g + 96.0, PRIME_CROWN, Color("#6f767d"))
			_prime_crown(ring)
		else:
			var roof := CONCEPT_ROOF if height >= 85.0 else PRIME_DECK
			var top := 85.0 if height >= 85.0 else 29.6
			_prism(ring, _g - 1.2, _g + 4.6, PRIME_PLINTH, Color.TRANSPARENT)
			if height >= 85.0:
				_prism(ring, _g + 4.6, _g + 18.9, PRIME_GRID, Color.TRANSPARENT)
				_prism(ring, _g + 18.9, _g + top, PRIME_WALL, roof,
						M_SKIN + float(S_BANDS) / 16.0, M_STONE)
			else:
				_prism(ring, _g + 4.6, _g + top, PRIME_GRID, roof)
			_prime_fronts(ring, height >= 85.0)
	_collide(site["zone"][1])


func _kolmex_fronts(ring: PackedVector2Array) -> void:
	for edge in ring.size():
		var width := _office_edge(ring, edge)
		if width < 1.8:
			continue
		kit_night("office_rows", 29.6)
		var out := _b
		if out.x < -0.85 and width > 40.0:
			_office_ribbons(width, 5.25, 8, 3.62, 1.83, [1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1],
					KOLMEX_STONE, KOLMEX_WALL.darkened(0.29))
			kit_lesenes(0.06, width - 0.06, _g + 4.3, _g + 34.4, 2, KOLMEX_STONE, 0.46)
			var shop_bays := kit_rhythm(2.0, width - 2.0, [1, 1, 1.6, 1, 1, 1])
			for i in shop_bays.size():
				var u := shop_bays[i]
				if i == 2:
					kit_lobby(u - 4.0, u + 4.0, 3.55, OFFICE_LOBBY)
				else:
					kit_shopfront(u, _g + 0.28, _g + 3.15, 2.8, KOLMEX_FRAME,
							KOLMEX_WALL.darkened(0.28), KOLMEX_STONE.darkened(0.22))
			kit_shade(0.28, width - 0.28, _g + 4.22, 0.34, KOLMEX_STONE)
		elif out.y > 0.8 and width > 40.0:
			_office_ribbons(width, 5.25, 8, 3.62, 1.83,
					[1.6, -0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], KOLMEX_STONE,
					KOLMEX_WALL.darkened(0.24))
			kit_lesenes(0.06, width - 0.06, _g + 4.3, _g + 34.4, 2, KOLMEX_STONE, 0.46)
			kit_lobby(width * 0.16, width * 0.33, 3.15, OFFICE_LOBBY)
		else:
			var margin := minf(width * 0.11, 0.60)
			for floor in 7:
				kit_ribbon(margin, width - margin, _g + 5.4 + 3.35 * floor, 1.02,
						3.1, KOLMEX_FRAME, KOLMEX_WALL.darkened(0.34))


func _prime_fronts(ring: PackedVector2Array, shaft: bool) -> void:
	for edge in ring.size():
		var width := _office_edge(ring, edge)
		# Small shoulders and the shared contact between the two building parts stay solid.
		if width < 15.0 or (not shaft and _b.y < -0.85):
			continue
		if shaft and _b.y > 0.82:
			kit_lesenes(width * 0.28, width * 0.28, _g + 29.65, _g + 84.72, 1, PRIME_FRAME, 1.36)
			continue
		kit_night("office_rows", 85.0 if shaft else 29.6)
		var rhythm := [1, 1, 1, 1, 1, 1, 1]
		if _b.y > 0.82:
			rhythm = [1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1]
		elif shaft and absf(_b.x) > 0.85:
			rhythm = [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
		var ceiling := 18.74 if shaft else 29.38
		_office_curtains(width, 4.74, ceiling, 4 if shaft else 7, rhythm, PRIME_GRID, PRIME_WALL)
		if not shaft and _b.y > 0.82:
			kit_lesenes(width * 0.319, width * 0.319, _g + 4.74, _g + 29.35, 1, PRIME_FRAME, 0.93)
			kit_lobby(width * 0.38, width * 0.87, 4.0, OFFICE_LOBBY)
			kit_shade(width * 0.12, width * 0.91, _g + 4.56, 0.38, PRIME_PLINTH)
		elif not shaft:
			kit_shopfront(width * 0.5, _g + 0.25, _g + 3.37, 2.8, PRIME_FRAME,
					PRIME_WALL.darkened(0.20), PRIME_PLINTH.darkened(0.19))


func _prime_crown(ring: PackedVector2Array) -> void:
	var lights: Array[Vector3] = []
	var centre := _centre(ring)
	for edge in ring.size():
		var point := ring[edge].lerp(centre, 0.07)
		lights.append(Vector3(point.x, _g + 96.275, point.y))
		var width := _office_edge(ring, edge)
		if _b.y > 0.82:
			kit_letters("PRIMA", width * 0.54, _g + 90.6, 2.34, Color("#e6c58e"), M_LAMP)
	## The kit registers the same centres for halos so Prime gets one set of roof lamps.
	kit_aviation(lights, 0.55)


func _office_edge(ring: PackedVector2Array, edge: int) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	return kit_front_out(a, b, _out(ring, a, b))


## Fit the grouped vision fields between the visible piers on a straight facade.
func _office_curtains(width: float, bottom: float, top: float, floors: int, rhythm: Array,
		frame: Color, glass: Color) -> void:
	var centres := kit_rhythm(0.48, width - 0.48, rhythm)
	var unit := (width - 0.96) / _office_rhythm_sum(rhythm)
	var i := 0
	for value in rhythm:
		var weight := float(value)
		if weight <= 0.0:
			continue
		var half := unit * weight * 0.5 - 0.095
		var u := centres[i]
		kit_curtain(u - half, u + half, _g + bottom, _g + top, 2.0 * half,
				(top - bottom) / floors, glass, frame, frame.darkened(0.19))
		i += 1


## Draw the fixed bay rhythm as continuous ribbons with masonry breaks between groups.
func _office_ribbons(width: float, bottom: float, floors: int, step: float, height: float,
		rhythm: Array, frame: Color, glass: Color) -> void:
	var centres := kit_rhythm(0.52, width - 0.52, rhythm)
	var unit := (width - 1.04) / _office_rhythm_sum(rhythm)
	var bay := 0
	var i := 0
	while i < rhythm.size():
		var weight := float(rhythm[i])
		if weight <= 0.0:
			i += 1
			continue
		var first := centres[bay] - weight * unit * 0.5 + 0.16
		var count := 1
		while i + count < rhythm.size() and float(rhythm[i + count]) == weight:
			count += 1
		var last := centres[bay + count - 1] + weight * unit * 0.5 - 0.16
		for level in floors:
			kit_ribbon(first, last, _g + bottom + level * step, height,
					(last - first) / count, frame, glass)
		bay += count
		i += count


func _office_rhythm_sum(rhythm: Array) -> float:
	var sum := 0.0
	for value in rhythm:
		sum += absf(float(value))
	return sum
