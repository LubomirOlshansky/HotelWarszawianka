extends "res://scripts/landmarks/shared.gd"
## The Moliera and Trębacka street fronts and the Kozia yards. The plan frames follow
## the mapped blocks, while their volumes and roofs follow the lane's December 26 survey.

const MOL_SAND := Color("#d3c4a0")
const MOL_FRAME := Color("#3a332c")
const MOL_FELT := Color("#54575b")
const MOL_PLASTER := Color("#cbb891")
const MOL_PALE := Color("#e9debf")
const MOL_PATINA := Color("#6c8379")
const MOL_RED := Color("#793d3b")
const MOL_SHOP := Color("#e8ac68")
const MOL_GLASS := Color("#41484a")
const MOL_SKYLIGHT := Color("#92adbb")
const MOL_WHITE := Color("#eee9da")
const TRE_WALL := Color("#ebdfbf")
const TRE_BASE := Color("#cfae7f")
const TRE_TRIM := Color("#f0e6cf")
const TRE_ZINC := Color("#a9b6c2")
const KOZ_CREAM := Color("#e8d9b8")
const KOZ_OCHRE := Color("#e3c98f")
const KOZ_PINK := Color("#dfb7a0")
const KOZ_TILE := Color("#b5533a")
const KOZ_BROWN := Color("#5d4038")
const BIO_WALL := Color("#e9dfc9")
const BIO_FRAME := Color("#6a6a66")
const BIO_PANEL := Color("#8a6650")
const BIO_ROOF := Color("#7b7e80")

const MOL_O := Vector2(-802.3, -1032.0)
const MOL_A := Vector2(-850.0, -1147.3)
const TRE_O := Vector2(-783.5, -1034.1)
const TRE_A := Vector2(-709.6, -1057.1)
const KOZ_O := Vector2(-779.0, -1105.0)
const KOZ_A := Vector2(-718.0, -1126.6)
const YARD_O := Vector2(-787.1, -1076.6)
const YARD_A := Vector2(-804.9, -1119.5)
const BIO_O := Vector2(-718.1, -982.8)
const BIO_A := Vector2(-727.5, -1025.9)


func _find_moliera_sites() -> void:
	var probes := {
		"moliera2": [Vector2(-827, -1114), Vector2(-802, -1051)],
		"trebacka4": [Vector2(-754, -1057)],
		"kozia_yard": [Vector2(-735, -1120)],
		"trebacka_biuro": [Vector2(-714, -1014)],
		"moliera_yard": [Vector2(-794, -1099), Vector2(-812, -1107), Vector2(-796, -1130)],
	}
	for key: String in probes:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in probes[key]:
			var ring := _tallest_at(at)
			if ring.size() < 3:
				break
			outlines.append(ring)
		if outlines.size() != probes[key].size():
			continue
		var zone: Array = []
		for ring: PackedVector2Array in outlines:
			zone.append(ring)
		if key in ["trebacka4", "kozia_yard"]:
			# LoD2 and the outline renderer remove whole buildings by their centre, which
			# can land in a court or passage. The hull is for replacement, not geometry.
			zone.append(Geometry2D.convex_hull(outlines[0]))
		_add_site(key, zone)
		sites[-1]["outlines"] = outlines


func _build_moliera_sites(site: Dictionary) -> void:
	var outlines: Array[PackedVector2Array] = site["outlines"]
	_g = _ground_under(outlines[0])
	for ring: PackedVector2Array in outlines:
		_g = minf(_g, _ground_under(ring))
	_mode = M_STONE
	kit_reel_site(site["key"])
	match site["key"]:
		"moliera2":
			_mol_slab()
		"trebacka4":
			_mol_palace()
		"kozia_yard":
			_mol_kozia()
		"trebacka_biuro":
			_mol_office()
		"moliera_yard":
			_mol_back_houses()
	kit_reel_site("")


## A front in a fixed survey frame. The specified endpoints run with the outside on the left.
func _mol_front(origin: Vector2, along: Vector2, a: Vector2, b: Vector2) -> float:
	var axis := (along - origin).normalized()
	var cross := Vector2(-axis.y, axis.x)
	return kit_front(origin + axis * a.x + cross * a.y, origin + axis * b.x + cross * b.y)


## The arcade has a solid core behind its shopfronts and a proper underside above the walk.
func _mol_slab() -> void:
	kit_front(MOL_O, MOL_A)
	var ground := _g - 1.0
	var spring := _g + 5.2
	var roof := _g + 15.85
	var ring := _lpoly([[0, 0], [124.8, 0], [124.8, 13.2], [10.4, 12.8], [9.9, 19.65], [0, 18.6]])
	var core := _lpoly([[0, 4.1], [124.8, 4.1], [124.8, 13.2], [10.4, 12.8], [9.9, 19.65], [0, 18.6]])
	var entrance_end := _rect(0.76, 2.05, 0.76, 2.05)
	var north_end := _rect(124.62, 2.05, 0.18, 2.05)
	var arcade_soffit := _rect(63.16, 2.05, 61.64, 2.05)
	_prism(core, ground, spring, MOL_PLASTER, Color.TRANSPARENT)
	_prism(entrance_end, ground, spring, MOL_SAND, Color.TRANSPARENT)
	_prism(north_end, ground, spring, MOL_PLASTER, Color.TRANSPARENT)
	_prism(ring, spring, roof, MOL_PLASTER, Color.TRANSPARENT)
	_soffit(arcade_soffit, spring, MOL_SAND.darkened(0.27))
	_collide(core)
	_collide(entrance_end)
	_collide(north_end)
	_mol_slab_roof(ring, roof)

	var w := _mol_front(MOL_O, MOL_A, Vector2(124.8, 0), Vector2.ZERO)
	kit_use(Use.OFFICE)
	kit_flat(0.0) # Profile: office_rows
	kit_night("office_rows", 16.0)
	kit_ledge(0.06, w - 0.05, roof - 0.47, 0.46, MOL_PALE, 0.19, MOL_PATINA)
	kit_shade(0.08, w - 0.08, roof - 0.47, 0.09, MOL_SAND)
	kit_faceted_ashlar(0.08, w - 0.08, spring + 0.04, roof - 0.57, 1.85, MOL_SAND)
	var rhythm: Array = []
	for group in 7:
		rhythm.append_array([1.75, 1.0, 1.75, 1.0])
	var cols := kit_rhythm(1.0, w - 2.0, rhythm)
	for row in 2:
		kit_reel_tag("moliera", row + 1, 0)
		for i in cols.size():
			var wide := i % 2 == 0
			kit_casement(cols[i], spring + 0.93 + row * 4.50, 3.04 if row == 0 else 2.86,
					1.43 if wide else 0.64, MOL_FRAME, MOL_GLASS,
					Bars.QUARTERS if wide else Bars.NONE, false)
	kit_use(Use.RETAIL)
	var bays := 22
	var step := (w - 3.4) / bays
	for bay in bays + 1:
		var u := 0.62 + step * bay
		for delta in [-0.32, 0.32]:
			var axis: float = u + delta
			var pier := _rect(axis, -0.58, 0.15, 0.37)
			_lbox(axis, -0.58, 0.15, 0.37, _ground_under(pier) - 0.35, spring, MOL_PALE)
			_collide(pier)
	for bay in bays:
		var u := 0.62 + step * (bay + 0.5)
		kit_face(-4.1)
		kit_reel_tag("arcade", 0, bay)
		kit_shop_pane(u, _g + 0.25, spring - 0.62, 1.86, MOL_FRAME, MOL_GLASS, MOL_SHOP)
		# Narrowly spaced pavement bollards leave pedestrian routes between each pair of piers.
		for offset in [-0.81, 0.81]:
			var at: float = u + offset
			var foot := _rect(at, 0.17, 0.085, 0.085)
			var y := _ground_under(foot)
			_lbox(at, 0.17, 0.085, 0.085, y - 0.15, y + 0.80, BIO_FRAME)
			_collide_low(foot, 0.80)
	kit_face(0.0)
	_mol_slab_end(spring, roof)
	_mol_front(MOL_O, MOL_A, Vector2(10.4, 12.8), Vector2(124.8, 13.2))
	kit_use(Use.OFFICE)
	kit_flat(0.0) # Profile: office_rows
	kit_night("office_rows", 16.0)
	kit_panes(_spread(3.0, 111.5, 27), [_g + 1.3, spring + 1.0, spring + 5.5], 2.08, 2.40, MOL_GLASS)


func _mol_slab_end(spring: float, roof: float) -> void:
	var w := _mol_front(MOL_O, MOL_A, Vector2.ZERO, Vector2(0, 18.6))
	kit_flat(0.0) # Profile: office_rows
	kit_night("office_rows", 16.0)
	kit_faceted_ashlar(0.08, w - 0.08, spring + 0.04, roof - 0.57, 1.85, MOL_SAND)
	kit_ledge(0.06, w - 0.05, roof - 0.47, 0.46, MOL_PALE, 0.19, MOL_PATINA)
	var cols := kit_rhythm(0.45, w - 0.45, [1.0, 1.62, 0.88, 1.62, 1.0])
	for row in 2:
		kit_reel_tag("trebacka", row + 1, 0)
		for i in cols.size():
			var wide := i % 2 == 1
			var bars := Bars.QUARTERS if wide else (Bars.NONE if i == 2 else Bars.MULLION)
			kit_casement(cols[i], spring + 0.93 + row * 4.50, 2.92, 1.62 if wide else 0.75,
					MOL_FRAME, MOL_GLASS, bars, false)
	kit_use(Use.RETAIL)
	kit_door(cols[0], _g + 0.04, 3.15, 0.84, MOL_PALE, MOL_FRAME)
	for i in [1, 3]:
		kit_shop_pane(cols[i], _g + 0.55, _g + 3.75, 1.5, MOL_FRAME, MOL_GLASS, MOL_SHOP)
		kit_shop_awning(cols[i], _g + 4.12, 1.54, MOL_RED)
	for i in [2, 4]:
		kit_casement(cols[i], _g + 1.25, 1.68, 0.68, MOL_FRAME, MOL_GLASS, Bars.NONE, true)


func _mol_slab_roof(ring: PackedVector2Array, y: float) -> void:
	var well := _rect(42.0, 7.6, 4.3, 2.3)
	_cap_holes(ring, [well], y, MOL_FELT)
	for e in well.size():
		var a := well[e]
		var b := well[(e + 1) % well.size()]
		_wall(a, b, y - 0.68, y, -_out(well, a, b), MOL_PALE)
	_cap(well, y - 0.68, MOL_SKYLIGHT)
	for j in 2:
		for i in 3 + j:
			var u := 11.0 + i * 7.3 + j * 2.6
			var v := 3.8 + j * 4.6
			_lbox(u, v, 2.75, 1.25, y, y + 0.72, MOL_WHITE, M_STONE, BIO_ROOF.lightened(0.16))
	_lbox(54.5, 8.45, 1.4, 0.85, y, y + 2.8, MOL_WHITE)
	_lbox(85.0, 8.5, 1.75, 1.52, y, y + 1.91, MOL_PLASTER, M_STONE, MOL_FELT.darkened(0.08))
	for u in [93.5, 100.5, 111.0, 117.5]:
		_lbox(u, 7.9, 0.49, 0.42, y, y + 0.41, BIO_FRAME)


## The shared roof kit supplies the pitches and folded seams. The rectangles here are
## the main range, its projecting centre and the two independent court wings.
func _mol_hipped_metal(u0: float, u1: float, v0: float, v1: float, y: float, rise: float, zinc: Color) -> void:
	var hip := minf(u1 - u0, v1 - v0) * 0.41
	var ridge0 := Vector3(u0 + hip, y + rise, (v0 + v1) * 0.5)
	var ridge1 := Vector3(u1 - hip, y + rise, ridge0.z)
	if v1 - v0 > u1 - u0:
		ridge0 = Vector3((u0 + u1) * 0.5, y + rise, v0 + hip)
		ridge1 = Vector3(ridge0.x, y + rise, v1 - hip)
	var corners := [Vector3(u0, y, v0), Vector3(u1, y, v0), Vector3(u1, y, v1), Vector3(u0, y, v1)]
	var ridges := [ridge0, ridge1, ridge1, ridge0] if ridge0.z == ridge1.z else [ridge0, ridge0, ridge1, ridge1]
	for i in 4:
		var j := (i + 1) % 4
		kit_seamed_pitch(corners[i], corners[j], ridges[i], ridges[j], zinc, 1.55)
	for t in [0.25, 0.5, 0.75]:
		var p := ridge0.lerp(ridge1, t)
		_lbox(p.x, p.z, 0.32, 0.31, p.y - 0.32, p.y + 0.95, KOZ_TILE.darkened(0.14))


func _mol_palace() -> void:
	kit_front(TRE_O, TRE_A)
	var foot := _g - 0.85
	var eaves := _g + 15.15
	var base := _g + 4.15
	var middle := _g + 16.02
	var low := _g + 10.4
	var main := _lpoly([[6, -0.48], [29.6, -0.48], [29.6, 0.24], [47.8, 0.24],
			[47.8, -0.48], [71.5, -0.48], [71.5, -16.2], [63, -16.2], [63, -42],
			[50, -42], [50, -16.2], [27.3, -16.2], [27.3, -41.5], [14.5, -41.5],
			[14.5, -16.2], [6, -16.2]])
	_prism(main, foot, base, TRE_BASE, Color.TRANSPARENT)
	_prism(main, base, eaves, TRE_WALL, Color.TRANSPARENT)
	_prism(_rect(38.7, -7.98, 9.1, 8.22), eaves, middle, TRE_WALL, Color.TRANSPARENT)
	_collide(main)
	for link in [_rect(3.0, -7.75, 3.0, 7.85), _rect(74.45, -8.05, 2.95, 8.05)]:
		_prism(link, foot, low, TRE_WALL.darkened(0.05), TRE_ZINC.darkened(0.08))
		_collide(link)
	_mol_hipped_metal(5.96, 29.54, -16.2, -0.47, eaves, 3.35, TRE_ZINC)
	_mol_hipped_metal(29.6, 47.8, -16.2, 0.26, middle, 3.05, TRE_ZINC.lerp(MOL_PATINA, 0.2))
	_mol_hipped_metal(47.86, 71.54, -16.2, -0.47, eaves, 3.35, TRE_ZINC)
	_mol_hipped_metal(14.45, 27.34, -41.57, -16.23, eaves, 3.55, TRE_ZINC)
	_mol_hipped_metal(49.96, 63.04, -42.07, -16.23, eaves, 3.55, TRE_ZINC)

	kit_use(Use.OFFICE)
	_mol_palace_street(0.0, 6.0, 0.10, 4, low, 0)
	_mol_palace_street(6.0, 29.6, -0.48, 6, eaves, 1)
	_mol_palace_street(29.6, 47.8, 0.24, 5, middle, 2)
	_mol_palace_street(47.8, 71.5, -0.48, 6, eaves, 1)
	_mol_palace_street(71.5, 77.4, 0.0, 3, low, 0)
	for edge in [
		[Vector2(14.5, -41.5), Vector2(14.5, -16.2), 6],
		[Vector2(27.3, -16.2), Vector2(27.3, -41.5), 6],
		[Vector2(50, -42), Vector2(50, -16.2), 6],
		[Vector2(63, -16.2), Vector2(63, -42), 6],
		[Vector2(50, -16.2), Vector2(27.3, -16.2), 6],
		[Vector2(27.3, -41.5), Vector2(14.5, -41.5), 3],
		[Vector2(63, -42), Vector2(50, -42), 3],
	]:
		var w := _mol_front(TRE_O, TRE_A, edge[0], edge[1])
		kit_flat(0.0) # Profile: office_rows
		kit_night("office_rows", 16.0)
		kit_panes(_spread(1.5, w - 1.5, edge[2]), [_g + 1.25, _g + 5.4, _g + 9.2, _g + 12.55],
				1.25, 1.73, MOL_GLASS)
	var wall := _mol_front(TRE_O, TRE_A, Vector2(27.3, -41.2), Vector2(50.0, -41.2))
	kit_wall(0.0, wall, foot, _g + 5.2, TRE_WALL.darkened(0.07))
	kit_pier_slots(_spread(1.7, wall - 1.7, 10), foot, _g + 5.2, 0.20, 0.16, TRE_TRIM)
	_collide(_rect(wall * 0.5, -0.2, wall * 0.5, 0.2))


func _mol_palace_street(u0: float, u1: float, v: float, bays: int, top: float, kind: int) -> void:
	var w := _mol_front(TRE_O, TRE_A, Vector2(u0, v), Vector2(u1, v))
	kit_flat(0.0) # Profile: office_rows
	kit_night("office_rows", 16.0)
	var cols := _spread(0.5 + 0.5 * (w - 1.0) / bays, w - 0.5 - 0.5 * (w - 1.0) / bays, bays)
	kit_ledge(0.10, w - 0.10, _g + 0.13, 0.96, TRE_BASE, 0.10)
	kit_ledge(0.10, w - 0.10, top - 0.35, 0.34, TRE_TRIM, 0.23 if kind == 2 else 0.16)
	kit_shade(0.10, w - 0.10, top - 0.41, 0.11, TRE_WALL)
	if kind == 0:
		kit_gateway(w * 0.5, _g, 3.47, 1.12, TRE_BASE)
		kit_casements(cols, [_g + 5.04, _g + 7.45], 1.25, 0.31, TRE_TRIM, MOL_GLASS, Bars.NONE, false)
		return
	kit_bands(0.12, w - 0.12, _g + 1.0, _g + 4.08, 0.52, TRE_BASE)
	for i in cols.size():
		var u: float = cols[i]
		if kind == 2 and i == 2:
			kit_door(u, _g + 0.05, 3.55, 0.81, TRE_TRIM, MOL_FRAME)
			kit_use(Use.LOBBY)
			kit_lobby(u - 0.57, u + 0.57, 2.65, MOL_SHOP, true)
			kit_use(Use.OFFICE)
		else:
			kit_casement(u, _g + 1.35, 1.95, 0.71, TRE_TRIM, MOL_GLASS, Bars.MULLION, true)
			if kind == 2:
				kit_proud_block(u - 1.03, u - 0.81, 0.06, _g + 1.35, _g + 3.3, MOL_RED)
				kit_proud_block(u + 0.81, u + 1.03, 0.06, _g + 1.35, _g + 3.3, MOL_RED)
		kit_reel_tag("trebacka", 1, i)
		if kind == 2:
			kit_tenement_window(u, _g + 5.18, 3.06, 0.83, TRE_TRIM, TRE_TRIM, Head.HOOD, MOL_GLASS, Bars.MULLION)
			if i in [1, 3]:
				kit_balcony_run(u - 0.98, u + 0.98, _g + 5.04, Rail.PICKET, MOL_FRAME, TRE_BASE, 0.72)
		else:
			kit_casement(u, _g + 5.27, 2.66, 0.80, TRE_TRIM, MOL_GLASS, Bars.MULLION, true)
		for row in 2:
			kit_reel_tag("trebacka", row + 2, i)
			kit_casement(u, _g + 9.42 + row * 3.20, 1.68, 0.68, TRE_TRIM, MOL_GLASS, Bars.MULLION, false)
	if kind == 2:
		kit_reel_tag("trebacka", 4, 0)
		kit_casements(cols, [_g + 15.12], 0.42, 0.41, TRE_TRIM, MOL_GLASS, Bars.NONE, false)
		kit_ledge(0.1, w - 0.1, top - 0.02, 0.45, TRE_TRIM, 0.15)


func _mol_kozia() -> void:
	kit_front(KOZ_O, KOZ_A)
	var g := _g
	var eaves := g + 10.2
	var foot := g - 0.85
	var north := _rect(32.25, 6.05, 33.25, 6.35)
	var south := _rect(28.0, 22.6, 29.6, 3.0)
	var end := _lpoly([[57.6, 13.1], [65.5, 12.4], [65.5, -1.0], [72.85, -1.0],
			[73.25, 24.85], [57.6, 25.4]])
	var lane := _lpoly([[65.5, -1.0], [70.3, -41.4], [66.3, -42.3], [65.7, -54.2],
			[78.9, -58.2], [73.0, -1.0]])
	_prism(north, foot, eaves, KOZ_CREAM, Color.TRANSPARENT)
	_prism(south, foot, g + 9.25, KOZ_OCHRE, Color.TRANSPARENT)
	_prism(end, foot, eaves, KOZ_PINK, Color.TRANSPARENT)
	_prism(lane, foot, eaves, KOZ_CREAM, Color.TRANSPARENT)
	_collide(north)
	_collide(south)
	_collide(end)
	_collide(lane)

	# The north bar has its own hipped west end. The two long pitches meet on one ridge.
	var ridge0 := Vector3(4.7, g + 15.4, 6.05)
	var ridge1 := Vector3(61.3, g + 15.4, 6.05)
	kit_seamed_pitch(Vector3(-1, eaves, -0.3), Vector3(65.5, eaves, -0.3), ridge0, ridge1, KOZ_BROWN, 100.0)
	kit_seamed_pitch(Vector3(-1, eaves, 12.4), Vector3(65.5, eaves, 12.4), ridge0, ridge1, KOZ_TILE, 100.0)
	kit_seamed_pitch(Vector3(-1, eaves, -0.3), Vector3(-1, eaves, 12.4), ridge0, ridge0, KOZ_TILE, 100.0)
	kit_seamed_pitch(Vector3(65.5, eaves, -0.3), Vector3(65.5, eaves, 12.4), ridge1, ridge1, KOZ_BROWN, 100.0)
	var pitch := 5.2 / 6.35
	kit_use(Use.FLAT)
	kit_flat(5.4, true) # Profile: flats_warm
	kit_night("flats_warm")
	for u: float in _spread(5.4, 59.0, 12):
		kit_small_barrel_dormer(_w(u, 2.0), -_b, eaves + 2.3 * pitch, pitch, KOZ_BROWN, MOL_WHITE, MOL_GLASS)
	for u: float in _spread(7.2, 56.5, 8):
		kit_pitch_rooflight(Vector3(u, eaves + 2.85 * pitch, 9.55), Vector2(0.9, 0.93),
				Vector2(0, -pitch), KOZ_BROWN, MOL_SKYLIGHT)
	for u in [9.0, 23.0, 41.5, 57.0]:
		_lbox(u, 6.05, 0.3, 0.3, g + 15.10, g + 16.45, MOL_WHITE)
	# The narrow south range sheds into the passage. Its clay finish turns orange by Kozia.
	var y := g + 9.25
	var high := y + 2.85
	kit_seamed_pitch(Vector3(-1.6, y, 19.6), Vector3(57.6, y, 19.6),
			Vector3(-1.6, high, 25.6), Vector3(57.6, high, 25.6), KOZ_BROWN, 100.0)
	_wall(_w(-1.6, 25.6), _w(57.6, 25.6), y, high, _b, KOZ_OCHRE)
	_mol_close_shed_end(-1.6, 19.6, 25.6, y, high, -_a, KOZ_OCHRE)
	_mol_close_shed_end(57.6, 19.6, 25.6, y, high, _a, KOZ_OCHRE)
	for u: float in _spread(4.0, 52.5, 8):
		kit_peak_dormer(_w(u, 21.15), -_b, y + 1.55 * 0.475, 1.15, 0.65, 0.475, KOZ_BROWN)
		kit_pitch_rooflight(Vector3(u + 2.05, y + 2.05 * 0.475, 21.65), Vector2(0.72, 0.75),
				Vector2(0, 0.475), KOZ_BROWN, MOL_SKYLIGHT)
	var end_ridge := _lpoly([[62.8, 16.8], [66.9, 16.65], [68.0, 6.5], [70.0, 6.5],
			[70.3, 20.6], [62.8, 20.75]])
	_frustum(end, eaves, end_ridge, eaves + 3.35, KOZ_TILE, KOZ_TILE.darkened(0.09), end)
	var lane_ridge := _lpoly([[69.2, -5.6], [73.6, -41.4], [73.0, -42.5], [72.1, -50.9],
			[74.1, -52.2], [69.8, -5.6]])
	_frustum(lane, eaves, lane_ridge, eaves + 3.35, KOZ_TILE, KOZ_TILE.darkened(0.10), lane)
	for definition in [
		[Vector2(65.5, -0.3), Vector2(-1, -0.3), 18, false],
		[Vector2(-1, 12.4), Vector2(61.0, 12.4), 16, false],
		[Vector2(57.6, 19.6), Vector2(-1.6, 19.6), 16, false],
		[Vector2(-1.6, 25.6), Vector2(57.6, 25.6), 16, false],
		[Vector2(73, -1), Vector2(78.9, -58.2), 13, true],
		[Vector2(70.3, -41.4), Vector2(65.5, -1), 10, false],
	]:
		var w := _mol_front(KOZ_O, KOZ_A, definition[0], definition[1])
		_mol_home_rows(w, definition[2], [_g + 0.98, _g + 4.06, _g + 7.15], definition[3])
	var w := _mol_front(KOZ_O, KOZ_A, Vector2(73.25, 24.85), Vector2(72.85, -1))
	var bay := w / 7.0
	var cols := _spread(bay * 0.5, w - bay * 0.5, 7)
	var gate: float = cols[2]
	kit_use(Use.FLAT)
	kit_flat(5.4, true) # Profile: flats_warm
	kit_night("flats_warm")
	kit_casements(cols, [_g + 0.98, _g + 4.25, _g + 7.15], 1.35, 0.51,
			MOL_WHITE, MOL_GLASS, Bars.MULLION, false, Color.TRANSPARENT, [Vector2i(2, 0)])
	kit_gateway(gate, _g, 2.72, 1.12, TRE_BASE)
	kit_bands(0.1, gate - 1.47, _g + 0.80, _g + 3.83, 0.72, KOZ_OCHRE)
	kit_bands(gate + 1.47, w - 0.10, _g + 0.80, _g + 3.83, 0.72, KOZ_OCHRE)


func _mol_close_shed_end(u: float, v0: float, v1: float, y: float, high: float, n: Vector2, colour: Color) -> void:
	var a := _w(u, v0)
	var b := _w(u, v1)
	var uv := Vector2(-1, -1)
	_tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, high, b.y),
			Vector3(n.x, 0, n.y), colour, uv, uv, uv, -1.0)


func _mol_home_rows(w: float, count: int, rows: Array, dressed: bool, hw := 0.51) -> void:
	kit_use(Use.FLAT)
	kit_flat(5.4, true) # Profile: flats_warm
	kit_night("flats_warm")
	var gap := w / count
	var cols := _spread(gap * 0.5, w - gap * 0.5, count)
	if dressed:
		kit_casements(cols, rows, 1.35, hw, MOL_WHITE, MOL_GLASS, Bars.MULLION, false)
	else:
		kit_paired_panes(cols, rows, 0.96, 1.34, MOL_GLASS)


func _mol_back_houses() -> void:
	kit_front(YARD_O, YARD_A)
	var foot := _g - 0.85
	var tall := _g + 13.35
	var long_eaves := _g + 11.45
	var tower := _rect(8.32, 3.3, 8.32, 3.3)
	var long_house := _rect(31.52, 3.65, 14.88, 3.65)
	var store := _rect(37.8, -8.0, 7.3, 7.95)
	var annex := _lpoly([[46.4, 0], [56.4, 0], [58.3, 15.1], [58.75, 20.5],
			[55.95, 21.1], [56.3, 23.1], [44.6, 25.0], [43.1, 14.6], [46.4, 13.8]])
	_prism(tower, foot, tall, KOZ_CREAM, Color.TRANSPARENT)
	_prism(long_house, foot, long_eaves, KOZ_CREAM, Color.TRANSPARENT)
	_gable(0.0, 16.64, 3.3, 3.3, tall, 2.2, KOZ_CREAM, KOZ_TILE)
	_gable(16.64, 46.4, 3.65, 3.65, long_eaves, 2.6, KOZ_CREAM, KOZ_TILE)
	_prism(store, foot, _g + 6.4, MOL_WHITE, MOL_FELT.darkened(0.09))
	_prism(annex, foot, _g + 9.1, KOZ_CREAM, KOZ_TILE.darkened(0.15))
	_hip(50.7, 10.5, 4.05, 9.8, _g + 9.1, 3.5, KOZ_TILE)
	_prism(_lpoly([[-0.05, -0.05], [46.45, -0.05], [46.45, 0.22], [-0.05, 0.22]]),
			foot, _g + 14.05, MOL_PLASTER, MOL_PLASTER.darkened(0.11))
	for u in [5.2, 13.2, 24.5, 39.5]:
		var h := _g + (15.55 if u < 16.64 else 14.05)
		_lbox(u, 3.5, 0.29, 0.31, h - 0.36, h + 0.93, MOL_WHITE)
	for ring in [tower, long_house, store, annex]:
		_collide(ring)
	var w := _mol_front(YARD_O, YARD_A, Vector2(0, 6.6), Vector2(16.64, 6.6))
	_mol_home_rows(w, 4, [_g + 1.0, _g + 3.95, _g + 6.98, _g + 10.12], true)
	w = _mol_front(YARD_O, YARD_A, Vector2(16.64, 7.3), Vector2(46.4, 7.3))
	_mol_home_rows(w, 7, [_g + 1.0, _g + 4.1, _g + 7.45], true)
	kit_pediment(w * 0.5, 4.6, long_eaves - 0.28, 1.30, TRE_TRIM, KOZ_TILE, 0.30)
	w = _mol_front(YARD_O, YARD_A, Vector2(30.5, -15.95), Vector2(30.5, -0.05))
	_mol_home_rows(w, 3, [_g + 1.35, _g + 4.1], true)
	w = _mol_front(YARD_O, YARD_A, Vector2(58.0, 12.65), Vector2(56.4, 0.0))
	_mol_home_rows(w, 3, [_g + 1.15, _g + 4.05, _g + 6.72], false)


func _mol_office() -> void:
	kit_front(BIO_O, BIO_A)
	var foot := _g - 0.80
	var sill := _g + 3.6
	var roof := _g + 21.4
	var base := _lpoly([[0.0, 0], [44.1, 0], [44.1, 12.3], [37.6, 12.3],
			[37.6, 15.9], [30.2, 15.9], [29.8, 11.3], [0.15, 11.3]])
	var core := _rect(22.05, 5.95, 22.05, 4.35)
	_prism(core, foot, sill, BIO_FRAME, Color.TRANSPARENT)
	_prism(base, sill, roof, BIO_WALL, BIO_ROOF)
	_soffit(base, sill, BIO_WALL.darkened(0.18))
	kit_ledge_ring(base, roof - 0.06, 0.25, MOL_WHITE, 0.13)
	# The open terrace cut into the Trębacka corner of the top storey.
	_lbox(3.6, 2.9, 2.9, 2.3, roof, roof + 0.35, MOL_WHITE, M_STONE, BIO_FRAME)
	_lbox(15.6, 6.0, 1.05, 4.3, roof, roof + 0.76, MOL_WHITE)
	for u in [25.0, 34.6]:
		_lbox(u, 6.03, 0.09, 4.3, roof, roof + 0.22, MOL_WHITE)
	_collide(core)
	var rows: Array = []
	for i in 5:
		rows.append(sill + 0.75 + i * 2.95)
	var w := _mol_front(BIO_O, BIO_A, Vector2(44.1, 0), Vector2.ZERO)
	kit_use(Use.OFFICE)
	kit_flat(0.0) # Profile: office_rows
	kit_night("office_rows", 21.78)
	# Close narrow windows in five long rows, a strip of slits under the roof, brown infill panels.
	kit_panes(_spread(1.1, w - 1.1, 33), rows, 0.86, 1.5, MOL_GLASS)
	kit_panes(_spread(w * 0.36, w * 0.74, 18), [roof - 1.75], 0.55, 0.85, MOL_GLASS)
	for y: float in rows:
		kit_shade(0.14, w - 0.14, y - 0.12, 0.10, BIO_WALL, 0.05)
	kit_face(0.03)
	for at: Vector2i in [Vector2i(5, 4), Vector2i(4, 3), Vector2i(9, 2), Vector2i(26, 3), Vector2i(29, 1), Vector2i(17, 1)]:
		kit_panes([1.1 + (w - 2.2) * (32 - at.x) / 32.0], [float(rows[at.y])], 2.0, 1.5, BIO_PANEL, 0.05, false)
	kit_face(-1.60)
	kit_use(Use.LOBBY)
	kit_lobby(1.1, 7.8, 2.82, MOL_SHOP, true)
	for u: float in _spread(9.0, 41.0, 9):
		kit_shop_pane(u, _g + 0.28, sill - 0.33, 1.22, BIO_FRAME, MOL_GLASS)
	var axes := _spread(0.68, w - 0.68, 10)
	for u: float in axes:
		var pier := _rect(u, -0.45, 0.21, 0.33)
		_prism(pier, _ground_under(pier) - 0.35, sill, BIO_WALL, Color.TRANSPARENT)
		_collide(pier)
	for e in [
		[Vector2(0.15, 11.3), Vector2(29.8, 11.3), 15],
		[Vector2(30.2, 15.9), Vector2(37.6, 15.9), 4],
		[Vector2(37.6, 12.3), Vector2(44.1, 12.3), 3],
	]:
		w = _mol_front(BIO_O, BIO_A, e[0], e[1])
		kit_use(Use.OFFICE)
		kit_flat(0.0) # Profile: office_rows
		kit_night("office_rows", 21.78)
		kit_panes(_spread(0.9, w - 0.9, roundi(e[2] * 1.45)), rows, 0.86, 1.5, MOL_GLASS)
	for e in [
		[Vector2(0, 0), Vector2(0.15, 11.3)],
		[Vector2(44.1, 12.3), Vector2(44.1, 0)],
	]:
		w = _mol_front(BIO_O, BIO_A, e[0], e[1])
		kit_flat(0.0) # Profile: office_rows
		kit_night("office_rows", 21.78)
		kit_casements([w * 0.38], rows, 0.92, 0.48, BIO_FRAME, MOL_GLASS, Bars.NONE, false)
