extends "res://scripts/landmarks/shared.gd"
## Two offices on the west side of Marszałkowska. The plans follow the mapped corners in
## metres east along Nowogrodzka and south along Marszałkowska. Keeping the plans here lets
## the sector bake and the prebuilt city register the same buildings as the full map.

const OFFICE_ORIGIN := Vector2(-855.0, 650.0)
const OFFICE_EAST := Vector2(0.943, -0.333)
const OFFICE_SOUTH := Vector2(0.333, 0.943)
const OFFICE_FELT := Color("#696d6e")

## Wolf's podium joins parts 8040 and 8048. The short step on the south edge is visible from above.
const WOLF_BASE: Array[Vector2] = [
	Vector2(-1.4, 2.8), Vector2(20.1, 2.2), Vector2(53.4, 2.2), Vector2(53.9, 39.9),
	Vector2(25.8, 39.2), Vector2(25.8, 40.5), Vector2(-1.8, 39.6),
]
const WOLF_OVERHANG: Array[Vector2] = [
	Vector2(25.9, 38.9), Vector2(53.15, 39.6), Vector2(53.1, 31.4),
	Vector2(56.7, 31.4), Vector2(56.45, 41.4), Vector2(25.9, 40.65),
]
const WOLF_DECK := 31.4
const WOLF_HEAD := 49.3
## Neutral street colours from the August view. The lighter louvres are on the terrace side.
const WOLF_SHELL: Color = ALEJE_OFFICE_WALLS["wolf_marszalkowska"]
const WOLF_GLASS := Color("#30363b")
const WOLF_SILVER := Color("#c6cacc")
const WOLF_CLADDING := Color("#404346")
const WOLF_LOUVRE := Color("#898c8c")
const WOLF_PLANTING := Color("#737651")

## PKO's two-storey base begins on Nowogrodzka, then turns down Marszałkowska.
const PKO_CANOPY: Array[Vector2] = [
	Vector2(-1.2, -41.0), Vector2(50.9, -41.1), Vector2(53.0, -40.1), Vector2(54.25, -37.8),
	Vector2(54.45, -15.0), Vector2(44.3, -15.0), Vector2(44.3, -27.2), Vector2(-1.35, -26.8),
]
const PKO_RETURN: Array[Vector2] = [
	Vector2(41.0, -15.65), Vector2(53.85, -15.65), Vector2(54.0, 2.13), Vector2(41.0, 2.13),
]
## The low courtyard and the setback between the long podium and the south return belong to PKO.
const PKO_PLOT: Array[Vector2] = [
	Vector2(-1.2, -41.0), Vector2(54.0, -41.1), Vector2(54.45, -3.7), Vector2(53.85, 2.15),
	Vector2(20.1, 2.15), Vector2(20.2, 2.95), Vector2(17.2, 2.95), Vector2(17.1, -27.2),
	Vector2(-1.35, -26.65),
]
const PKO_PODIUM := 8.1
const PKO_HEAD := 43.0
const PKO_STOREYS := 11
const PKO_FLOOR := 3.0
## The August view separates light, nearly neutral ribs from dark blue glass.
const PKO_PALE: Color = ALEJE_OFFICE_WALLS["pko_marszalkowska"]
const PKO_BLUE := Color("#384d60")
const PKO_YARD := Color("#777a7a")


## Convert measured plans to world metres for the shape, the replacement zones and the colliders.
func _office_ring(plan: Array[Vector2]) -> PackedVector2Array:
	var ring := PackedVector2Array()
	for p: Vector2 in plan:
		ring.append(OFFICE_ORIGIN + p.x * OFFICE_EAST + p.y * OFFICE_SOUTH)
	return ring


func _office_rect(e0: float, s0: float, e1: float, s1: float) -> PackedVector2Array:
	return _office_ring([Vector2(e0, s0), Vector2(e1, s0), Vector2(e1, s1), Vector2(e0, s1)])


## The outline removes the old LoD2 run by its box centre. The small probe east of Wolf covers
## the mapped glazing seam (8046), whose vertex mean sits outside the new main wall.
func _find_aleje_offices() -> void:
	_add_site("wolf_marszalkowska", [
		_office_ring(WOLF_BASE), _office_ring(WOLF_OVERHANG), _square(Vector2(-798.5, 647.7), 0.6),
	])
	_add_site("pko_marszalkowska", [_office_ring(PKO_PLOT)])


func _build_wolf_marszalkowska(_site: Dictionary) -> void:
	var base := _office_ring(WOLF_BASE)
	_g = _ground_under(base)
	var deck := _g + WOLF_DECK
	_prism(base, _g - 0.85, deck, WOLF_SHELL, OFFICE_FELT, M_STONE, M_STONE)
	_collide(base)
	_collide_span(base, _g + 5.0, deck + 0.38)
	_ring_slab(base, deck - 0.28, deck + 0.04, 0.13, WOLF_SILVER.darkened(0.14))
	_parapet(base, deck + 0.04, 0.34, WOLF_SILVER.darkened(0.12))
	_wolf_street(base)
	_wolf_yard(base)

	var overhang := _office_ring(WOLF_OVERHANG)
	_hang(overhang, _g + 3.65, _g + 8.3, WOLF_CLADDING, OFFICE_FELT, PAL_DARK_STEEL)
	_collide_span(overhang, _g + 3.65, _g + 8.3)
	for edge: int in [3, 4]:
		var w := _mh_front(overhang, edge, "retail_podium")
		kit_use(Use.RETAIL)
		kit_ribbon(0.24, w - 0.24, _g + 4.22, 2.95, 1.85, WOLF_SHELL, WOLF_GLASS)
		kit_ledge(0.08, w - 0.08, _g + 7.46, 0.53, WOLF_SILVER.darkened(0.1), 0.14)

	var plant := _office_rect(6.25, 2.85, 50.9, 19.35)
	_wolf_plant(plant)
	_wolf_terrace()


## The silver fins stand in front of the dark glazing and stop over the tall ground floor.
## The brighter south face and the two street runs have different fin widths and projection.
func _wolf_street(base: PackedVector2Array) -> void:
	for edge: int in [2, 3, 5]:
		var w := _mh_front(base, edge, "office_late")
		var runs := [Vector3(0.24, w - 0.24, 14 if edge == 3 else 15)]
		if edge == 2:
			runs = [Vector3(0.24, w * 0.70, 21), Vector3(w * 0.74, w - 0.24, 7)]
		for run: Vector3 in runs:
			var u0 := run.x
			var u1 := run.y
			var bays := int(run.z)
			kit_curtain(u0, u1, _g + 4.8, _g + WOLF_DECK - 0.42, (u1 - u0) / bays, 5.24,
					WOLF_GLASS, WOLF_SHELL.lightened(0.09), WOLF_SHELL.darkened(0.12))
			var fins := WOLF_SILVER.darkened(0.22) if edge == 2 and run.x < 1.0 else WOLF_SILVER
			kit_pier_slots(_spread(u0, u1, bays), _g + 5.1, _g + WOLF_DECK - 0.42,
					0.20 if edge == 2 else 0.26, 0.31, fins)
		if edge == 2:
			kit_stair_strip(w * 0.719, _g + 4.9, _g + WOLF_DECK - 0.54, 0.46, WOLF_CLADDING, WOLF_GLASS, 5.2)
		kit_use(Use.RETAIL)
		kit_ledge(0.16, w - 0.16, _g + 4.13, 0.48, WOLF_CLADDING, 0.20)
		if edge == 2:
			kit_shop_band(0.35, w * 0.65 - 0.14, _g + 0.32, _g + 3.7, 3.6, WOLF_GLASS)
			kit_shop_band(w * 0.79 + 0.14, w - 0.35, _g + 0.32, _g + 3.7, 3.6, WOLF_GLASS)
			kit_lobby(w * 0.65, w * 0.79, 3.45, PAL_GLASS_STEEL, true)
		else:
			kit_shop_band(0.35, w - 0.35, _g + 0.32, _g + 3.7, 3.6, WOLF_GLASS)


## In the yard the charcoal wall has narrow, offset lights. Toward the bank only low
## window ribbons break the broad blank wall, with a glazed corner at the street end.
func _wolf_yard(base: PackedVector2Array) -> void:
	var w := _mh_front(base, 6, "office_late")
	var cols := _spread(1.5, w * 0.71, 10)
	for row: int in 5:
		for u: float in cols:
			kit_casement(u + 0.25 * (row % 2), _g + 8.35 + row * 4.25,
					2.65, 0.39, WOLF_SILVER.darkened(0.22), WOLF_GLASS, Bars.NONE, false)
	kit_use(Use.LOBBY)
	kit_stair_strip(w * 0.86, _g + 4.4, _g + WOLF_DECK - 0.6, 0.58, WOLF_CLADDING, WOLF_GLASS, 4.4)

	w = _mh_front(base, 0, "office_late")
	for row: int in 3:
		kit_ribbon(2.0, w - 1.2, _g + 4.7 + row * 3.45, 1.22, 1.5, WOLF_SHELL, WOLF_GLASS)
	var bankside := WOLF_CLADDING.lightened(0.28)
	kit_ledge(0.18, w * 0.67, _g + 14.8, WOLF_DECK - 15.18, bankside, 0.10)
	w = _mh_front(base, 1, "office_late")
	kit_ledge(w * 0.48, w - 0.18, _g + 14.8, WOLF_DECK - 15.18, bankside, 0.10)
	kit_curtain(0.32, w * 0.46, _g + 5.0, _g + WOLF_DECK - 0.5, 1.4, 5.15,
			WOLF_GLASS, WOLF_SHELL, WOLF_SILVER)


## The grey louvres on the west and terrace sides turn to a plain charcoal head by the street.
func _wolf_plant(plant: PackedVector2Array) -> void:
	var low := _g + WOLF_DECK
	var high := _g + WOLF_HEAD
	_prism(plant, low, high, WOLF_CLADDING, OFFICE_FELT, M_STONE, M_STONE)
	_collide_span(plant, low, high + 0.65)
	_parapet(plant, high, 0.65, WOLF_LOUVRE)
	for edge: int in [2, 3]:
		var w := _mh_front(plant, edge, "office_late")
		kit_face(0.06)
		kit_wall(0.14, w - 0.14, low + 0.09, high - 0.06, WOLF_LOUVRE.darkened(0.10))
		kit_ledge(0.24, w - 0.24, low + 6.2, 3.2, WOLF_LOUVRE.lightened(0.20), 0.07)
		kit_face(0.15)
		var n := roundi(w / 0.48)
		kit_lesenes(0.18, w - 0.18, low + 0.15, high - 0.1, n, WOLF_LOUVRE.lightened(0.07), 0.13)
		if edge == 3:
			kit_shade(1.1, w * 0.59, low + 9.35, 3.08, WOLF_CLADDING, 0.07)
	for edge: int in [0, 1]:
		var w := _mh_front(plant, edge)
		kit_ledge(0.12, w - 0.12, low + 0.55, 0.32, WOLF_CLADDING.lightened(0.13))
		kit_ledge(0.12, w - 0.12, high - 0.30, 0.30, WOLF_CLADDING.lightened(0.13))
	_roof_rows(plant, OFFICE_ORIGIN, OFFICE_EAST, OFFICE_SOUTH, func(_p: Vector2) -> float: return high, [
		["patch", 29.0, 11.2, 20.4, 6.6, 0.05],
		["pale", 17.0, 9.4, 5.8, 3.0, 1.0],
		["fans", 30.0, 7.6, 1.6, 3.3, 1.13],
		["fans", 37.6, 11.0, 1.9, 4.6, 1.4],
		["pale", 45.7, 11.3, 2.1, 5.0, 0.78],
		["fans", 18.5, 17.37, 9.7, 0.88, 0.45],
		["fans", 38.4, 17.37, 9.7, 0.88, 0.45],
	])


## The terrace wraps the rectangular glass field with planted beds and a grey perimeter walk.
## Its framed cells use the same flush roof light as the kit's other glazed roofs.
func _wolf_terrace() -> void:
	var y := _g + WOLF_DECK
	for bed: Vector4 in [
		Vector4(0.9, 4.35, 4.6, 33.6), Vector4(5.5, 34.5, 23.9, 37.7),
		Vector4(26.6, 34.45, 51.35, 37.45), Vector4(42.05, 20.35, 51.4, 33.27),
		Vector4(5.6, 21.35, 13.15, 32.8), Vector4(15.4, 31.05, 39.65, 33.2),
	]:
		var ring := _office_rect(bed.x, bed.y, bed.z, bed.w)
		_prism(ring, y, y + 0.19, PAL_PALE_CONCRETE, WOLF_PLANTING, M_STONE, M_STONE)
		_ring_slab(ring, y + 0.10, y + 0.23, 0.11, PAL_ROOF_GRAVEL)
	var field := _office_rect(14.4, 19.58, 40.7, 30.4)
	_prism(field, y, y + 0.28, WOLF_SHELL, WOLF_CLADDING, M_STONE, M_STONE)
	kit_front(OFFICE_ORIGIN, OFFICE_ORIGIN + OFFICE_EAST)
	for row: int in 5:
		for col: int in 14:
			var glass := PAL_GLASS_NAVY.darkened(0.14 + 0.035 * ((row + col) % 3))
			kit_pitch_rooflight(Vector3(15.55 + col * 1.85, y + 0.23, 20.72 + row * 2.1),
					Vector2(1.79, 2.03), Vector2.ZERO, PAL_DARK_STEEL.lightened(0.19), glass)
	for e: float in [8.1, 11.6, 19.0, 27.7, 34.9, 42.4, 47.6]:
		_prism(_office_rect(e - 0.9, 33.55, e + 0.9, 34.05), y, y + 0.42,
				PAL_GREY_GRANITE, PAL_ROOF_GRAVEL, M_STONE, M_STONE)


func _build_pko_marszalkowska(_site: Dictionary) -> void:
	var canopy := _office_ring(PKO_CANOPY)
	_g = _ground_under(_office_ring(PKO_PLOT))
	var street_foot := _largest(Geometry2D.offset_polygon(canopy, -0.95, Geometry2D.JOIN_MITER))
	_prism(street_foot, _g - 0.85, _g + 3.75, PKO_YARD.darkened(0.21), Color.TRANSPARENT, M_STONE)
	_hang(canopy, _g + 3.75, _g + PKO_PODIUM, PKO_PALE, OFFICE_FELT, PKO_YARD)
	_collide(street_foot)
	_collide_span(canopy, _g + 3.75, _g + PKO_PODIUM)
	_pko_podium(canopy, street_foot)

	var shaft := _office_rect(5.9, -40.55, 44.45, -27.35)
	_pko_shaft(shaft)
	_pko_south()


## A shaded shop floor sits behind the canopy storey. Its broad glazed band turns at the
## street corner with the same fascia as on the longer side.
func _pko_podium(canopy: PackedVector2Array, foot: PackedVector2Array) -> void:
	for edge: int in canopy.size():
		var w := _mh_front(canopy, edge, "retail_podium")
		if w > 3.0:
			kit_use(Use.RETAIL)
			kit_ribbon(0.28, w - 0.28, _g + 4.88, 1.82, 2.8, PKO_YARD, PAL_GLASS_DARK)
			kit_shade(0.14, w - 0.14, _g + 4.45, 0.42, PKO_PALE, 0.06)
		elif w > 1.3:
			kit_use(Use.RETAIL)
			kit_panes([w * 0.5], [_g + 4.88], w - 0.43, 1.82, PAL_GLASS_DARK)
	for edge: int in foot.size():
		var w := _mh_front(foot, edge, "retail_podium")
		if w > 2.4:
			kit_use(Use.RETAIL)
			kit_shop_band(0.3, w - 0.3, _g + 0.19, _g + 3.3, 3.2, PAL_GLASS_DARK)


## The navy ribbons follow each floor around the shaft. Wider pane groups carry the night
## pattern while the closely spaced pale ribs give the bank its finer daytime cadence.
func _pko_shaft(shaft: PackedVector2Array) -> void:
	var y := _g + PKO_PODIUM
	var top := _g + PKO_HEAD
	_prism(shaft, y, top, PKO_PALE, OFFICE_FELT, M_STONE, M_STONE)
	_collide_span(shaft, y, top + 0.68)
	_parapet(shaft, top, 0.68, PKO_PALE)
	for edge: int in shaft.size():
		var w := _mh_front(shaft, edge, "office_late")
		var ribs := 34 if edge % 2 == 0 else 11
		for floor: int in PKO_STOREYS:
			var level := y + floor * PKO_FLOOR
			kit_face(0.0)
			kit_ledge(0.08, w - 0.08, level + 0.07, 0.42, PKO_PALE.darkened(0.04), 0.23)
			kit_ribbon(0.14, w - 0.14, level + 0.64, 1.83, 3.25, PKO_YARD.darkened(0.10), PKO_BLUE)
			if edge == 1:
				kit_face(0.055)
				kit_pier_slots(_spread(0.22, w - 0.22, ribs), level + 0.66, level + 2.46,
						0.25, 0.16, PKO_PALE, false)
			else:
				kit_face(0.10)
				kit_lesenes(0.25, w - 0.25, level + 0.66, level + 2.46, ribs, PKO_PALE, 0.17)
		kit_face(0.0)
		kit_ledge(0.08, w - 0.08, top - 1.48, 0.21, PKO_PALE.lightened(0.13), 0.20)
	_roof_rows(shaft, OFFICE_ORIGIN, OFFICE_EAST, OFFICE_SOUTH, func(_p: Vector2) -> float: return top, [
		["patch", 24.4, -34.35, 17.6, 5.55, 0.05],
		["box", 25.2, -35.0, 6.35, 3.2, 0.93],
		["pale", 13.8, -34.2, 2.5, 1.6, 0.70],
		["fans", 36.75, -33.9, 2.65, 1.25, 0.82],
	])


## The taller south return overlooks a service roof and the short link along Wolf.
## Its yard wall has punched windows and a single stack of stair glazing.
func _pko_south() -> void:
	var wing := _office_ring(PKO_RETURN)
	var court := _office_rect(17.2, -27.05, 40.9, 1.75)
	var inset := _office_rect(25.8, -24.85, 38.6, -6.2)
	var link := _office_rect(20.2, -3.75, 40.95, 2.0)
	_prism(court, _g - 0.85, _g + 5.5, PKO_YARD, PAL_ROOF_DARK, M_STONE, M_STONE)
	_prism(inset, _g + 5.5, _g + 6.45, PAL_GREY_GRANITE, PAL_ROOF_PALE, M_STONE, M_STONE)
	_prism(link, _g + 4.85, _g + 9.4, PKO_YARD.darkened(0.12), OFFICE_FELT, M_STONE, M_STONE)
	_prism(wing, _g - 0.85, _g + 28.2, PKO_YARD, OFFICE_FELT, M_STONE, M_STONE)
	_collide(court)
	_collide_span(inset, _g + 5.5, _g + 6.45)
	_collide_span(link, _g + 4.85, _g + 9.4)
	_collide(wing)
	_collide_span(wing, _g + 5.0, _g + 28.62)
	_parapet(wing, _g + 28.2, 0.42, PKO_PALE.darkened(0.10))
	for edge: int in wing.size():
		var w := _mh_front(wing, edge, "office_late")
		var cols := _spread(0.45, w - (2.9 if edge == 3 else 0.45), 6 if edge % 2 == 0 else 8)
		for row: int in 6:
			kit_panes(cols, [_g + 8.9 + row * 3.05], 0.96, 1.64, PAL_GLASS_DARK)
		if edge == 3:
			kit_use(Use.LOBBY)
			kit_stair_strip(w - 1.4, _g + 6.2, _g + 26.8, 0.48, PKO_YARD.lightened(0.15), PAL_GLASS_DARK, 3.05)
	var width := _mh_front(court, 3, "retail_podium")
	kit_shop_band(0.5, width - 0.5, _g + 0.5, _g + 3.45, 3.45, PAL_GLASS_DARK)
	_roof_rows(inset, OFFICE_ORIGIN, OFFICE_EAST, OFFICE_SOUTH, func(_p: Vector2) -> float: return _g + 6.45, [
		["fans", 31.9, -12.1, 0.9, 1.3, 0.62],
		["fans", 31.6, -19.5, 0.9, 1.3, 0.62],
	])
	_roof_rows(wing, OFFICE_ORIGIN, OFFICE_EAST, OFFICE_SOUTH, func(_p: Vector2) -> float: return _g + 28.2, [
		["box", 47.2, -6.4, 1.5, 3.1, 0.62],
	])
