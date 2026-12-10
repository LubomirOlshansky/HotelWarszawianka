extends "res://scripts/landmarks/shared.gd"
## Frascati and the adjoining Wiejska and Nullo fronts, built on their individual map rings.

# The second vertex identifies each ring in both centrum.json and the sector index.
# Frascati 4 and 6 share their first vertex.
const RINGS := {
	"frascati_3": Vector2(127.7, 808.2),
	"frascati_4": Vector2(192.4, 790.4),
	"frascati_6": Vector2(183.5, 775.5),
	"frascati_8_10": Vector2(206.0, 763.0),
	"frascati_8_10a": Vector2(247.4, 781.1),
	"frascati_12": Vector2(222.8, 706.1),
	"frascati_14": Vector2(235.9, 693.7),
	"nullo_13": Vector2(225.3, 758.6),
	"konopnickiej_3": Vector2(145.6, 776.6),
	"konopnickiej_5": Vector2(127.9, 751.5),
	"wiejska_12": Vector2(107.2, 819.4),
	"wiejska_12a": Vector2(130.9, 828.5),
	"wiejska_14": Vector2(91.7, 793.5),
	"sejm_fr_front_wing": Vector2(187.7, 827.0),
	"wiejska_10": Vector2(142.1, 890.5),
	"frascati_gate_north": Vector2(108.6, 858.7),
	"frascati_gate_south": Vector2(120.2, 873.5),
	"willa_pniewskiego": Vector2(269.2, 544.1),
}

const WALL_COOL := Color("#b5b6b1")
const WALL_OFFICE := Color("#b0a18b")
const RIBBON_BLUE := Color("#687582")
const WIN_WHITE := Color("#f0ede4")
const FRAME_CREAM := Color("#eee3cd")
const ENTRY_GLOW := Color("#f5d192")


func _find_frascati() -> void:
	var keys_by_anchor := {}
	for key: String in RINGS:
		keys_by_anchor[RINGS[key]] = key
	var outlines := {}
	for building: Dictionary in data.get("buildings", []):
		var points: Array = building["p"]
		if points.size() < 6:
			continue
		var anchor := Vector2(points[2], points[3])
		if keys_by_anchor.has(anchor):
			outlines[keys_by_anchor[anchor]] = _pts(points)
	for key: String in RINGS:
		if outlines.has(key):
			var ring: PackedVector2Array = outlines[key]
			_add_site(key, [ring])
			sites[-1]["raw"] = ring


func _frascati_front(ring: PackedVector2Array, edge: int, profile := "flats_warm", end := -1) -> float:
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()] if end < 0 else ring[end]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night(profile)
	if profile == "flats_warm":
		kit_flat(6.0)
	return width


func _frascati_shell(ring: PackedVector2Array, high: float, wall: Color, roof: Color) -> void:
	_prism(ring, _g - 0.8, _g + high, wall, roof)


func _frascati_rows(sills: Array) -> Array:
	var out: Array = []
	for y: float in sills:
		out.append(_g + y)
	return out


## Each exposed front supplies its own rhythm and sill levels.
func _frascati_elevation(ring: PackedVector2Array, edge: int, rhythm: Array, sills: Array,
		height: float, half: float, frame := WIN_WHITE, profile := "flats_warm", skip: Array = []) -> Array[float]:
	var w := _frascati_front(ring, edge, profile)
	var bays := kit_rhythm(0.38, w - 0.38, rhythm)
	var spacing := (w - 0.76) / float(rhythm.size())
	kit_casements(bays, _frascati_rows(sills), height, minf(half, spacing * 0.4),
			frame, PAL_GLASS_DARK, Bars.MULLION, false, Color.TRANSPARENT, skip)
	return bays


func _frascati_court(ring: PackedVector2Array, edges: Array, sills: Array, profile := "flats_warm") -> void:
	var rows := _frascati_rows(sills)
	for edge: int in edges:
		var w := _frascati_front(ring, edge, profile)
		kit_panes(_spread(0.7, w - 0.7, maxi(1, roundi(w / 3.5))), rows, 1.12, 1.36, PAL_GLASS_DARK)


func _frascati_entry(u: float, hw := 0.75, y := 0.15) -> void:
	kit_door(u, _g + y, 2.25, hw, PAL_WARM_GRANITE, PAL_DARK_DOOR)
	kit_edge_line(Vector2(u - 0.16, _g + y + 2.65), Vector2(u + 0.16, _g + y + 2.65), ENTRY_GLOW, 0.12)


func _frascati_rear_cap(ring: PackedVector2Array, edge: int, y: float, rise: float,
		wall: Color, roof: Color, depth: float, inset: float, span := 0.72) -> void:
	var w := _frascati_front(ring, edge)
	_lbox(w * 0.5, -inset - depth * 0.5, w * span * 0.5, depth * 0.5, _g + y, _g + y + rise, wall, M_STONE, roof)


func _build_frascati_site(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["raw"]
	_g = _ground_under(ring)
	_mode = M_STONE
	_collide(ring)
	match String(site["key"]):
		"frascati_3": _frascati_three(ring)
		"frascati_4": _frascati_four(ring)
		"frascati_6": _frascati_six(ring)
		"frascati_8_10": _frascati_eight(ring)
		"frascati_8_10a": _frascati_eight_a(ring)
		"frascati_12": _frascati_twelve(ring)
		"frascati_14": _frascati_fourteen(ring)
		"nullo_13": _frascati_nullo(ring)
		"konopnickiej_3": _frascati_konopnickiej_three(ring)
		"konopnickiej_5": _frascati_konopnickiej_five(ring)
		"wiejska_12": _frascati_wiejska_twelve(ring)
		"wiejska_12a": _frascati_wiejska_twelve_a(ring)
		"wiejska_14": _frascati_wiejska_fourteen(ring)
		"sejm_fr_front_wing": _frascati_sejm_wing(ring)
		"wiejska_10": _frascati_wiejska_ten(ring)
		"frascati_gate_north": _frascati_guardhouse(ring, 4, 0)
		"frascati_gate_south": _frascati_guardhouse(ring, 1, 0)
		"willa_pniewskiego": _frascati_pniewski(ring)


func _frascati_three(ring: PackedVector2Array) -> void:
	var wall := PAL_CREAM_STONE
	_frascati_shell(ring, 19.9, wall, PAL_ROOF_DARK)
	_frascati_rear_cap(ring, 14, 19.9, 2.85, wall, PAL_ROOF_DARK, 8.0, 2.7)
	var rows := [4.1, 7.2, 10.3, 13.4, 16.5]
	for edge: int in [14, 17]:
		var bays := _frascati_elevation(ring, edge, [1, 1, 1, 1, 1, 1], rows, 2.05, 0.92)
		var w := _front_w
		kit_ledge(0.08, w - 0.08, _g - 0.35, 3.50, PAL_DARK_GRANITE, 0.065)
		kit_face(0.065)
		var skip := [Vector2i(3, 0)] if edge == 17 else []
		kit_casements(bays, [_g + 0.55], 1.95, 0.85, PAL_IRON, PAL_GLASS_DARK, Bars.MULLION, false,
				Color.TRANSPARENT, skip)
		kit_face(0.0)
		kit_ledge(0.08, w - 0.08, _g + 19.65, 0.27, PAL_WHITE_STONE)
		if edge == 14:
			for y: float in [7.1, 10.2, 13.3]:
				for u: float in bays:
					kit_balcony_run(u - 0.97, u + 0.97, _g + y, Rail.GLASS, RIBBON_BLUE, PAL_WHITE_STONE, 0.8)
			kit_balcony_run(0.12, w - 0.12, _g + 19.9, Rail.GLASS, RIBBON_BLUE, wall, 0.36)
			kit_balcony(3.23, _g + 3.62, 2.99, Balcony.IRON, PAL_IRON, PAL_WHITE_STONE, 0.82)
		else:
			kit_balcony(w * 0.5, _g + 3.62, w * 0.5 - 0.31, Balcony.IRON, PAL_IRON, PAL_WHITE_STONE, 0.82)
			kit_face(0.065)
			_frascati_entry(bays[3])
	_frascati_court(ring, [9, 11], [1.55, 4.45, 7.55, 10.65, 13.75, 16.85])


func _frascati_four(ring: PackedVector2Array) -> void:
	var wall := PAL_WHITE_STONE
	_prism(ring, _g - 0.8, _g + 0.91, RIBBON_BLUE, Color.TRANSPARENT)
	_prism(ring, _g + 0.91, _g + 12.55, wall, PAL_ROOF_DARK)
	var w := _frascati_front(ring, 7)
	kit_ledge(0.08, w - 0.08, _g + 12.2, 0.34, wall)
	var bands := kit_rhythm(2.45, w - 0.40, [1, 1, 1, 1, 1, 1, 1, 1])
	for y: float in [4.65, 8.55]:
		kit_ribbon(2.45, w - 0.4, _g + y, 1.32, bands[1] - bands[0], WIN_WHITE)
	kit_casements([1.24], _frascati_rows([1.0, 4.65, 8.55]), 1.26, 0.44, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_casements([3.2, 5.6, 8.0], [_g + 1.3], 1.35, 0.76, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_canopy(w - 3.02, _g + 3.24, 2.8, 1.75, wall, WALL_COOL)
	_frascati_entry(w - 2.6, 0.92)
	var upper := _rect(w * 0.5, -7.8, (w - 1.6) * 0.5, 5.9)
	_prism(upper, _g + 12.55, _g + 15.6, WALL_COOL, PAL_ROOF_DARK)
	kit_face(-1.9)
	kit_ribbon(1.15, w - 1.15, _g + 13.43, 0.94, 1.57, RIBBON_BLUE)
	kit_ledge(0.85, w - 0.85, _g + 15.54, 0.24, wall)
	_lbox(w * 0.57, -10.85, 1.23, 1.0, _g + 15.6, _g + 16.4, WALL_COOL, M_STONE, PAL_ROOF_GREY)
	_frascati_elevation(ring, 4, [1, 1, 1, 1], [1.25, 4.7, 8.55], 1.5, 0.82)
	_frascati_court(ring, [1, 3], [1.25, 4.7, 8.55])


func _frascati_six(ring: PackedVector2Array) -> void:
	var wall := PAL_SANDSTONE
	_frascati_shell(ring, 12.45, wall, PAL_ROOF_DARK)
	for edge: int in [0, 2, 3]:
		var w := _frascati_front(ring, edge)
		var bays := kit_rhythm(0.38, w - 0.38, [1.35, 1, 0.9] if edge == 0 else [1, 0.85])
		kit_ledge(0.05, w - 0.05, _g + 0.02, 1.43, PAL_GREY_GRANITE, 0.035)
		for y: float in [1.9, 5.15, 8.4]:
			for u: float in bays:
				kit_casement(u, _g + y, 1.65, 0.65, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
				kit_ledge(u - 0.73, u + 0.73, _g + y - 0.06, 0.15, PAL_IRON, 0.20)
	_frascati_front(ring, 4)
	_frascati_entry(_front_w * 0.50, 0.50)
	_frascati_court(ring, [5, 6, 8], [1.9, 5.15, 8.4])


func _frascati_eight(ring: PackedVector2Array) -> void:
	var wall := WALL_COOL
	_frascati_shell(ring, 16.05, wall, PAL_ROOF_GREY)
	var bays := _frascati_elevation(ring, 2, [1.25, 1, 1, 1, 1], [1.45, 4.55, 7.65, 10.75, 13.85], 1.39, 1.01,
			WIN_WHITE, "flats_warm", [Vector2i(2, 0)])
	var w := _front_w
	for y: float in [4.07, 7.17, 10.27, 13.37]:
		kit_balcony_run(0.20, bays[0] + 1.7, _g + y, Rail.GLASS, PAL_GLASS_PALE, PAL_PALE_CONCRETE, 1.32, wall)
	kit_canopy(bays[2], _g + 2.96, 2.27, 1.65, PAL_DARK_STEEL, wall)
	_frascati_entry(bays[2])
	kit_ledge(0.06, w - 0.06, _g + 15.78, 0.26, PAL_WHITE_STONE)
	_frascati_elevation(ring, 3, [1, 1, 1], [1.45, 4.55, 7.65, 10.75, 13.85], 1.39, 0.91)
	_frascati_court(ring, [1, 4], [1.45, 4.55, 7.65, 10.75, 13.85])


func _frascati_eight_a(ring: PackedVector2Array) -> void:
	var wall := PAL_PALE_CONCRETE
	_frascati_shell(ring, 14.15, wall, PAL_ROOF_DARK)
	_frascati_elevation(ring, 3, [1, 1, 1, 1], [1.75, 4.7, 7.65, 10.6], 1.48, 1.02)
	var w := _front_w
	kit_ledge(0.08, w - 0.08, _g + 0.15, 1.1, PAL_GREY_GRANITE, 0.035)
	kit_ledge(0.08, w - 0.08, _g + 13.96, 0.20, PAL_WHITE_STONE)
	_frascati_entry(w * 0.5)
	_frascati_court(ring, [0, 1, 2], [1.75, 4.7, 7.65, 10.6])


func _frascati_twelve(ring: PackedVector2Array) -> void:
	var wall := PAL_WHITE_STONE
	_frascati_shell(ring, 11.75, wall, PAL_ROOF_PALE)
	var w := _frascati_front(ring, 13)
	_hip(w * 0.5, -5.87, w * 0.48, 5.55, _g + 11.75, 2.25, PAL_ROOF_PALE)
	var bays := kit_rhythm(0.45, w - 0.45, [1, 1, 1, 1, 1, 1])
	kit_casements(bays, _frascati_rows([1.58, 5.3]), 2.32, 0.77, FRAME_CREAM, PAL_GLASS_DARK, Bars.CROSS, true,
			PAL_CREAM_STONE, [Vector2i(2, 0), Vector2i(3, 0)])
	kit_casements(bays, [_g + 9.7], 0.81, 0.56, FRAME_CREAM, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_ledge(0.05, w - 0.05, _g + 0.15, 1.11, PAL_GREY_GRANITE, 0.075)
	kit_cornice(0.1, w - 0.1, _g + 8.95, wall, 0.32, 0.40)
	kit_cornice(0.1, w - 0.1, _g + 11.45, wall, 0.32, 0.30)
	kit_pediment(w * 0.5, 4.2, _g + 11.45, 1.40, wall, PAL_ROOF_PALE, 0.45)
	kit_ledge(w * 0.5 - 3.52, w * 0.5 + 3.52, _g + 0.05, 0.27, PAL_GREY_GRANITE, 1.72)
	kit_colonnade(w * 0.5 - 2.93, w * 0.5 + 2.93, 4, 1.28, _g + 0.32, _g + 4.26, wall, 0.21)
	kit_canopy(w * 0.5, _g + 4.26, 3.51, 1.60, wall, PAL_PALE_CONCRETE)
	_frascati_entry(w * 0.5, 0.95)
	for edge: int in [14, 16, 18]:
		if edge != 18:
			_frascati_elevation(ring, edge, [1, 1] if edge == 14 else [1], [1.5, 5.25], 2.35, 0.69, FRAME_CREAM)
		else:
			_frascati_front(ring, edge)
		kit_cornice(0.05, _front_w - 0.05, _g + 8.95, wall, 0.32, 0.24)
		kit_ledge(0.05, _front_w - 0.05, _g + 0.15, 1.11, PAL_GREY_GRANITE, 0.06)
	_frascati_front(ring, 18)
	kit_stair_strip(_front_w * 0.70, _g + 1.5, _g + 7.6, 0.40, PAL_DARK_STEEL, PAL_GLASS_DARK, 1.5)
	_frascati_court(ring, [1, 4, 5, 10], [1.5, 5.25, 9.7])


func _frascati_fourteen(ring: PackedVector2Array) -> void:
	var wall := PAL_WHITE_STONE
	_frascati_shell(ring, 10.75, wall, PAL_ROOF_GREY)
	_frascati_elevation(ring, 11, [1, 1], [1.0, 4.05, 7.1], 1.72, 0.89)
	var width := _frascati_front(ring, 13)
	var bays := kit_rhythm(0.48, width - 0.48, [1, 1])
	kit_casements(bays, [_g + 1.03], 1.71, 0.86, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
	for y: float in [3.61, 6.66]:
		kit_loggia(width * 0.5, _g + y, 2.40, width * 0.5 - 0.4, Rail.GLASS,
				PAL_GLASS_PALE, wall)
		kit_ledge(0.37, width - 0.37, _g + y - 0.17, 0.16, PAL_RED_BRICK, 0.3)
	kit_ledge(0.1, width - 0.1, _g + 10.5, 0.22, PAL_CREAM_STONE)
	_frascati_entry(width * 0.50, 0.63)
	_frascati_court(ring, [0, 4, 8], [1.0, 4.05, 7.1])


func _frascati_nullo(ring: PackedVector2Array) -> void:
	var wall := PAL_WHITE_STONE
	_frascati_shell(ring, 13.34, wall, PAL_ROOF_PALE)
	var w := _frascati_front(ring, 2)
	_hip(w * 0.52, -4.4, w * 0.44, 4.1, _g + 13.34, 0.72, PAL_ROOF_PALE)
	var bays := kit_rhythm(0.40, w - 0.40, [1, 1.65, 1, 0.7])
	var rows := _frascati_rows([1.35, 4.5, 7.55, 10.35])
	kit_casements([bays[0], bays[2], bays[3]], rows, 1.65, 0.73, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, true,
			Color.TRANSPARENT, [Vector2i(2, 0)])
	kit_casements([bays[1]], rows, 1.65, 1.47, WIN_WHITE, PAL_GLASS_DARK, Bars.GRID, false)
	for y: float in [7.31, 10.1, 13.2]:
		kit_cornice(0.15, w - 0.15, _g + y, wall, 0.24, 0.23)
	kit_ledge(0.1, w - 0.1, _g + 0.06, 0.89, PAL_GREY_GRANITE, 0.05)
	_frascati_entry(bays[3])
	kit_canopy(bays[3], _g + 2.8, 1.0, 1.0, PAL_DARK_STEEL, wall)
	_frascati_elevation(ring, 1, [1, 1, 1], [1.35, 4.5, 7.55, 10.35], 1.58, 0.64)
	_frascati_court(ring, [5, 6], [1.35, 4.5, 7.55, 10.35])


func _frascati_konopnickiej_three(ring: PackedVector2Array) -> void:
	var wall := PAL_SANDSTONE
	_frascati_shell(ring, 17.9, wall, PAL_ROOF_DARK)
	_frascati_rear_cap(ring, 0, 17.9, 2.65, wall, PAL_ROOF_DARK, 7.0, 2.3, 0.86)
	var w := _frascati_front(ring, 0)
	var bays := kit_rhythm(0.5, w - 0.5, [1, 1.35, 0.85, 1.35, 1])
	var rows := _frascati_rows([4.0, 7.24, 10.48, 13.72])
	kit_casements([bays[0], bays[2], bays[4]], rows, 1.88, 0.91, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
	for index: int in [1, 3]:
		kit_oriel(bays[index], _g + 3.5, _g + 16.85, 2.26, PAL_WARM_GRANITE, WIN_WHITE, PAL_GLASS_DARK)
	kit_casements([bays[0], bays[1], bays[3], bays[4]], [_g + 1.12], 1.67, 0.76, WIN_WHITE,
			PAL_GLASS_DARK, Bars.MULLION, false)
	kit_ledge(0.05, w - 0.05, _g + 17.62, 0.25, PAL_CREAM_STONE)
	kit_canopy(bays[2], _g + 3.1, 1.28, 0.88, PAL_CREAM_STONE, wall)
	_frascati_entry(bays[2], 0.84)
	_frascati_court(ring, [2, 4, 6], [1.12, 4.0, 7.24, 10.48, 13.72])


func _frascati_konopnickiej_five(ring: PackedVector2Array) -> void:
	var wall := PAL_SANDSTONE
	_frascati_shell(ring, 18.2, wall, PAL_ROOF_DARK)
	_frascati_rear_cap(ring, 18, 18.2, 2.75, wall, PAL_ROOF_DARK, 7.25, 2.2, 0.89)
	var rows := [1.5, 4.64, 7.78, 10.92, 14.06]
	var bays := _frascati_elevation(ring, 18, [1.25, 1, 1.3, 1, 1.3, 1, 1.25], rows, 1.76, 1.1,
			WIN_WHITE, "flats_warm", [Vector2i(3, 0)])
	var w := _front_w
	kit_ledge(0.18, w - 0.18, _g + 17.84, 0.39, PAL_WARM_GRANITE)
	kit_ledge(0.15, w - 0.15, _g + 0.20, 0.78, PAL_GREY_GRANITE, 0.05)
	for y: float in [4.25, 7.39, 10.53, 13.67]:
		kit_balcony_run(bays[-2] - 1.15, bays[-1] + 1.03, _g + y, Rail.SCREEN, PAL_IRON, wall, 0.76)
	_frascati_entry(bays[3], 1.08)
	kit_face(-2.2)
	kit_panes(bays.slice(1, 6), [_g + 19.00], 1.26, 1.72, PAL_GLASS_DARK)
	_frascati_court(ring, [5, 6, 8, 9, 12, 14, 17], rows)


func _frascati_wiejska_twelve(ring: PackedVector2Array) -> void:
	var wall := PAL_WARM_GRANITE
	_frascati_shell(ring, 23.66, wall, PAL_ROOF_DARK)
	var bays := _frascati_elevation(ring, 7, [1, 1, 1, 1, 1], [6.28, 10.64, 15.0, 19.36],
			1.8, 0.90)
	var w := _front_w
	kit_ledge(0.06, w - 0.06, _g - 0.25, 5.18, PAL_GREY_GRANITE, 0.055)
	kit_face(0.055)
	kit_casements(bays, [_g + 0.43, _g + 3.05], 1.51, 0.72, WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false,
			Color.TRANSPARENT, [Vector2i(2, 0)])
	_frascati_entry(bays[2])
	kit_face(0.0)
	kit_ledge(0.06, w - 0.06, _g + 4.93, 0.25, PAL_SANDSTONE)
	kit_ledge(0.06, w - 0.06, _g + 23.42, 0.27, PAL_GREY_GRANITE)
	_frascati_court(ring, [0, 2, 4], [1.16, 3.05, 6.28, 10.64, 15.0, 19.36])


func _frascati_wiejska_twelve_a(ring: PackedVector2Array) -> void:
	var wall := PAL_WARM_GRANITE
	var base := ring.duplicate()
	base[4] += Vector2(-0.14, -0.79)
	var stone := Color("#817b6c")
	var overhang := _g + 3.5
	_prism(base, _g - 0.8, overhang, stone, Color.TRANSPARENT)
	_prism(ring, overhang, _g + 22.9, wall, PAL_ROOF_DARK)
	for edge: int in [3, 5]:
		_tri(Vector3(ring[edge].x, overhang, ring[edge].y),
				Vector3(ring[4].x, overhang, ring[4].y), Vector3(base[4].x, overhang, base[4].y),
				Vector3.DOWN, wall, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, 3.5)
	_frascati_rear_cap(ring, 3, 22.9, 0.95, wall, PAL_ROOF_GREY, 2.35, 3.4, 0.24)
	var rows := [3.82, 7.54, 11.26, 14.98, 18.70]
	for edge: int in [1, 2, 3, 4]:
		var rhythm := [1, 1, 1, 1, 1] if edge >= 3 else ([1, 1, 1] if edge == 1 else [1, 1])
		var upper := _frascati_front(ring, edge)
		var bays := kit_rhythm(0.38, upper - 0.38, rhythm)
		var upper_bays := bays.slice(1) if edge == 3 else bays
		kit_casements(upper_bays, _frascati_rows(rows), 1.91, minf(0.94, upper / (rhythm.size() * 2.4)),
				WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false)
		kit_ledge(0.08, upper - 0.08, _g + 22.67, 0.21, PAL_GREY_GRANITE)
		_frascati_front(base, edge)
		var w := _front_w
		bays = kit_rhythm(0.38, w - 0.38, rhythm)
		var skip := [Vector2i(2, 0)] if edge == 3 else []
		kit_casements(bays, [_g + 0.62], 2.06, minf(0.8, w / (rhythm.size() * 2.4)),
				WIN_WHITE, PAL_GLASS_DARK, Bars.MULLION, false, Color.TRANSPARENT, skip)
		if edge == 3:
			_frascati_entry(bays[2], 0.86)
			for row in 7:
				var sill := _g + row * 0.48
				var seam := 0.42 if row % 2 == 0 else 0.61
				for span: Vector2 in [Vector2(0.025, seam - 0.025), Vector2(seam + 0.025, 0.98)]:
					kit_ledge(span.x, span.y, sill + 0.025, 0.427,
							stone.lightened(0.05 + 0.045 * ((row + int(span.x > 0.2)) % 3)), 0.045)
	_frascati_front(ring, 3)
	var stone_tiles := [Color("#c4b9a1"), Color("#c9bda6"), Color("#beb39d")]
	for row in 16:
		var sill := overhang + 0.058 + row * 1.196
		for column in 3:
			var u := 0.05 + column * 1.29
			_kquad(u, u + 1.266, sill, sill + 1.17, 0.045, stone_tiles[(row * 2 + column) % 3], M_STONE)
	_frascati_publisher_sign(ring)
	_frascati_court(ring, [10, 11], rows)


func _frascati_publisher_sign(ring: PackedVector2Array) -> void:
	var w := _frascati_front(ring, 4)
	var u := w - 0.57
	var size := 1.12
	var word := "CZYTAJNiK"
	var ink := Color(0.045, 0.22, 0.53)
	for i in word.length():
		var y := _g + 19.25 - i * 1.58
		for bracket: float in [0.19, 0.91]:
			_lbox(u, 0.13, 0.04, 0.17, y + bracket, y + bracket + 0.052, PAL_DARK_STEEL)
		_lbox(u, 0.79, 0.066, size * 0.5, y, y + size, PAL_GREY_GRANITE)
		for side: float in [-1.0, 1.0]:
			var p := _w(u + side * 0.07, 0.79)
			var normal := Vector3(_a.x, 0.0, _a.y) * side
			signs.append([word[i], Vector3(p.x, y, p.y), normal, size / (Neon.ROW_H * Neon.PIXEL),
					ink, Neon.LANTERN_PANEL])


func _frascati_wiejska_fourteen(ring: PackedVector2Array) -> void:
	var wall := PAL_SANDSTONE
	var street := PackedVector2Array([ring[0], ring[1], ring[2], ring[16], ring[17], ring[18],
			ring[19], ring[20]])
	var court := PackedVector2Array()
	for i in range(2, 17):
		court.append(ring[i])
	_frascati_shell(street, 22.75, wall, PAL_PATINA_COPPER.darkened(0.32))
	_frascati_shell(court, 13.2, PAL_WARM_GRANITE, PAL_ROOF_DARK)
	var w := _frascati_front(ring, 20, "flats_warm", 0)
	var bands := kit_rhythm(1.08, w - 1.08, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	for y: float in [5.25, 9.26, 13.27, 17.28]:
		kit_ribbon(3.4, w - 3.4, _g + y, 1.89, bands[1] - bands[0], WIN_WHITE)
		kit_loggia(1.88, _g + y - 0.10, 2.09, 1.32, Rail.SCREEN, PAL_WARM_GRANITE, wall)
		kit_loggia(w - 1.88, _g + y - 0.10, 2.09, 1.32, Rail.SCREEN, PAL_WARM_GRANITE, wall)
		kit_shade(0.70, w - 0.70, _g + y - 0.12, 0.23, wall)
	kit_casements(bands, [_g + 1.06], 2.35, 0.93, PAL_DARK_STEEL, PAL_GLASS_DARK, Bars.MULLION, false,
			Color.TRANSPARENT, [Vector2i(5, 0)])
	_frascati_entry(bands[5], 0.85)
	for u: float in [bands[1], bands[4], bands[7], bands[10]]:
		kit_pilaster(u + 1.1, _g + 0.08, _g + 4.45, PAL_WARM_GRANITE, 0.48, 0.22)
	kit_cornice(0.11, w - 0.11, _g + 21.97, wall, 0.48, 0.26)
	kit_ledge(0.11, w - 0.11, _g + 4.54, 0.32, PAL_WARM_GRANITE)
	_frascati_court(ring, [0, 18], [1.2, 5.25, 9.26, 13.27, 17.28])
	_frascati_court(ring, [5, 7, 12, 15], [1.3, 4.55, 7.8, 10.62])


func _frascati_sejm_wing(ring: PackedVector2Array) -> void:
	var sills := [1.38, 5.1, 8.7, 12.3, 15.9, 19.5]
	_frascati_shell(ring, 23.7, WALL_OFFICE, PAL_ROOF_GREY)
	for edge: int in [2, 3, 7]:
		_frascati_elevation(ring, edge, [1, 1, 1] if edge == 2 else [1, 1, 1, 1, 1, 1], sills,
				1.57, 0.71, FRAME_CREAM, "office_rows")
		kit_ledge(0.14, _front_w - 0.14, _g + 23.46, 0.24, PAL_WARM_GRANITE)


func _frascati_wiejska_ten(ring: PackedVector2Array) -> void:
	var wall := WALL_OFFICE
	_frascati_shell(ring, 21.0, wall, Color("#8f4e50"))
	_frascati_rear_cap(ring, 25, 21.0, 1.25, PAL_WARM_GRANITE, PAL_ROOF_GREY, 3.1, 3.4, 0.27)
	var rows := [5.0, 8.52, 12.04, 15.56, 18.92]
	for edge: int in [0, 2, 6, 7, 8, 25, 42, 43]:
		var rhythm: Array = [1, 1]
		if edge == 7:
			rhythm = [1, 1, 1, 1, 1]
		elif edge == 25:
			rhythm = [1, 1, 1, 1, -1.6, 1, 1, 1]
		elif edge in [0, 42, 43]:
			rhythm = [1, 1, 1]
		var bays := _frascati_elevation(ring, edge, rhythm, rows, 1.69, 0.75, FRAME_CREAM, "office_rows")
		var w := _front_w
		kit_ledge(0.05, w - 0.05, _g - 0.37, 4.59, PAL_GREY_GRANITE, 0.055)
		kit_face(0.055)
		kit_casements(bays, [_g + 1.16], 1.76, minf(0.75, w / 5.5), FRAME_CREAM,
				PAL_GLASS_DARK, Bars.CROSS, false)
		kit_face(0.0)
		kit_ledge(0.05, w - 0.05, _g + 4.25, 0.32, PAL_WARM_GRANITE)
		kit_ledge(0.05, w - 0.05, _g + 18.1, 0.25, PAL_WARM_GRANITE)
		kit_ledge(0.05, w - 0.05, _g + 20.81, 0.24, PAL_GREY_GRANITE)
		if edge == 25:
			var u := (bays[3] + bays[4]) * 0.5
			kit_ledge(u - 2.18, u + 2.18, _g + 4.39, 13.58, PAL_DARK_GRANITE, 0.08)
			for offset: float in [-1.63, -0.54, 0.54, 1.63]:
				kit_pilaster(u + offset, _g + 4.4, _g + 17.95, PAL_DARK_STEEL, 0.42, 0.54)
			_frascati_entry(u, 1.13)
	_frascati_court(ring, [29, 30, 31], [1.16, 5.0, 8.52, 12.04, 15.56, 18.92], "office_rows")


func _frascati_guardhouse(ring: PackedVector2Array, door_edge: int, window_edge: int) -> void:
	var wall := PAL_WHITE_STONE
	_frascati_shell(ring, 3.25, wall, PAL_ROOF_GREY)
	var w := _frascati_front(ring, door_edge, "office_rows")
	var depth := 0.0
	for q: Vector2 in ring:
		depth = maxf(depth, -(q - _o).dot(_b))
	_hip(w * 0.51, -depth * 0.5, w * 0.49, depth * 0.44, _g + 3.25, 0.55, PAL_ROOF_GREY)
	kit_ledge_ring(ring, _g + 3.16, 0.27, wall, 0.18)
	kit_ledge_ring(ring, _g + 0.35, 0.25, PAL_WARM_GRANITE, 0.035)
	_frascati_entry(w * 0.51, 0.62)
	_frascati_elevation(ring, window_edge, [1], [0.88], 1.43, 0.61, FRAME_CREAM, "office_rows")
	for edge in ring.size():
		var span := _frascati_front(ring, edge, "office_rows")
		if edge == door_edge or edge == window_edge:
			kit_bands(0.07, span * 0.5 - 0.82, _g + 0.51, _g + 2.70, 0.57, wall)
			kit_bands(span * 0.5 + 0.82, span - 0.07, _g + 0.51, _g + 2.70, 0.57, wall)
		else:
			kit_bands(0.07, span - 0.07, _g + 0.51, _g + 2.70, 0.57, wall)


func _frascati_pniewski(ring: PackedVector2Array) -> void:
	var stone := PAL_GREY_STONE
	var w := _frascati_front(ring, 3, "public_dark", 5)
	var ground_street := maxf(map.terrain_height(ring[3].x, ring[3].y), map.terrain_height(ring[5].x, ring[5].y))
	# Preserve the extra garden level even in the flat-ground model viewer.
	var drop := clampf(ground_street - _g, 2.75, 4.0)
	var street := PackedVector2Array([ring[0], ring[1], ring[2], ring[3], ring[5],
			Vector2(258.85, 561.69), Vector2(259.82, 542.67)])
	var main_top := drop + 8.25
	_frascati_shell(ring, 5.7, PAL_GREY_GRANITE, PAL_ROOF_GREY)
	_prism(street, _g + 5.7, _g + main_top, stone, PAL_ROOF_PALE)
	# The road-side wall is nearly straight. Two bands of irregular openings sit in the rough stone.
	var bays := kit_rhythm(0.42, w - 0.42, [1, 1, 1.15, 1.15])
	kit_casements(bays, [_g + drop + 1.25, _g + drop + 4.51], 1.06, 0.59,
			PAL_DARK_GRANITE, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_bands(0.14, w - 0.14, _g + 5.76, _g + main_top - 0.21, 0.58, stone)
	kit_ledge(0.07, w - 0.07, _g + main_top, 0.23, PAL_WARM_GRANITE)
	var top := _rect(w * 0.47, -4.95, w * 0.42, 2.77)
	_prism(top, _g + main_top, _g + main_top + 2.95, PAL_PALE_CONCRETE, Color.TRANSPARENT)
	_lbox(w * 0.47, -4.98, w * 0.49, 3.47, _g + main_top + 2.95, _g + main_top + 3.28,
			PAL_DARK_STEEL, M_STONE, PAL_ROOF_DARK)
	kit_face(-2.18)
	kit_casements(bays, [_g + main_top + 0.83], 1.19, 0.97,
			PAL_DARK_STEEL, PAL_GLASS_DARK, Bars.MULLION, false)
	var side := _frascati_front(street, 6, "public_dark")
	_frascati_entry(side * 0.56, 0.75, drop + 0.1)
	_frascati_court(street, [4], [drop + 0.65, drop + 4.25], "public_dark")
	# The old garden salon reads as a four-column portico beneath the terrace.
	var garden := _frascati_front(ring, 14, "public_dark")
	kit_ledge(garden * 0.50 - 4.40, garden * 0.50 + 4.40, _g + 0.03, 0.32, PAL_WARM_GRANITE, 1.30)
	kit_colonnade(garden * 0.50 - 3.63, garden * 0.50 + 3.63, 4, 1.0,
			_g + 0.35, _g + 4.57, PAL_WARM_GRANITE, 0.29)
	_lbox(garden * 0.5, 0.55, 4.45, 0.70, _g + 4.57, _g + 5.75,
			PAL_WARM_GRANITE, M_STONE, PAL_ROOF_PALE)
	kit_casements([garden * 0.30, garden * 0.50, garden * 0.70], [_g + 0.46], 3.18, 1.03,
			PAL_DARK_GRANITE, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_balcony_run(garden * 0.23, garden * 0.77, _g + 5.71, Rail.SCREEN, PAL_DARK_STEEL,
			PAL_WARM_GRANITE, 0.42)
	_frascati_elevation(street, 5, [1, 1, 1, 1, 1], [drop + 2.8, drop + 5.88], 1.54, 0.71,
			PAL_DARK_STEEL, "public_dark")
