extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, Ujazdów and Łazienkowska:
## Zamek Ujazdowski, Legia's ground, WTS DeSki, the Sejm, Stacja Filtrów. Moved as it was from the
## one big file. landmarks.gd is the class the game makes; every file of game/scripts/landmarks/ is
## one link of its base chain (facade_kit.gd, common.gd, then the areas in the order of
## landmarks.gd's `extends` chain), so code here may use this file, common.gd and the facade kit,
## never another area: a helper two areas need goes to common.gd.


# --- Najwyższa Izba Kontroli, Filtrowa 57 -----------------------------------------------------

## Measured from the named outline in centrum.json. The northern notch opens onto Filtrowa
## and its middle face projects into the forecourt. See docs/landmarks/specs/nik.md.
const NIK_ORIGIN := Vector2(-1724.1, 1702.8)
const NIK_AXIS := Vector2(0.99912, 0.04193)
const NIK_PLAN := [[-0.4, -19.2], [18.6, -19.2], [18.6, -7.5], [15.3, -7.5],
		[15.3, 22.4], [21.7, 22.4], [21.7, 14.9], [41.1, 14.9], [41.1, 22.4],
		[46.1, 22.4], [46.1, 16.0], [47.8, 16.0], [47.8, -7.5], [44.4, -7.5],
		[44.4, -19.2], [63.3, -19.2], [63.3, 48.3], [63.7, 48.3], [63.7, 67.0],
		[56.7, 67.0], [56.7, 69.4], [63.7, 69.4], [63.7, 79.9], [56.7, 79.9],
		[56.7, 82.6], [1.7, 82.6], [1.7, 69.5], [6.7, 69.5], [6.7, 67.0],
		[-0.35, 67.0], [-0.35, 48.3], [0.15, 48.3], [0.15, 0.0], [-0.4, 0.0]]
const NIK_WING_ENDS := [0, 14]
const NIK_ARCADES := [1, 13]
const NIK_PORTAL := 6
const NIK_TOP := 19.22
const NIK_BASE := 1.45
const NIK_ARCADE_TOP := 4.55
## The Mapillary street views show warm pale plaster below a cooler attic and a grey cap.
const NIK_PLASTER := Color("#d5cbb7")
const NIK_FRAME := Color("#eee9dd")
const NIK_ACCENT := Color("#a49a82")
const NIK_PLINTH := Color("#858178")
const NIK_WING_BAYS := [1, 1, 1, 1]
const NIK_PORTAL_BAYS := [-0.65, 1, 1, 1, -0.65]
const NIK_BAYS := {
	1: [1, 1, 1], 3: [1, 1, 1, 1, 1, 1, 1, 1], 4: [1, 1], 5: [1, 1],
	7: [1, 1], 8: [1], 9: [1, 1], 11: [1, 1, 1, 1, 1, 1], 13: [1, 1, 1],
	15: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	17: [1, 1, 1, 1, 1], 18: [1, 1], 20: [1, 1], 21: [1, 1, 1], 22: [1, 1],
	24: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
	25: [1, 1, 1, 1], 26: [1], 28: [1, 1], 29: [1, 1, 1, 1, 1],
	31: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], 33: [1, 1, 1, 1, 1],
}
const NIK_COURT_BAYS := [[1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1],
		[1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1]]
const NIK_ROOF := Color("#777a7b")
## The simplified eagle in the entrance photo, with the spread wings and small crown.
const NIK_EAGLE := ["....#....", "#..##...#", "##..#..##", ".#######.", "..#####..", "...###...", "....#...."]


## The named SKINS outline registers the whole site and its collision. Use one terrain datum
## for the joined wings, the entrance cross-range and the south range.
func _build_nik(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_o = NIK_ORIGIN
	_a = NIK_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var ring := kit_ccw(_lpoly(NIK_PLAN))
	var court := kit_ccw(_urect(18.5, 44.1, 45.0, 58.5))
	_nik_massing(ring, court)
	_nik_roof(ring, court)
	_collide(outline)
	_collide(court)


## Trace the exterior and the open rear court with their own outward-facing frames.
func _nik_massing(ring: PackedVector2Array, court: PackedVector2Array) -> void:
	for edge in ring.size():
		var a := ring[edge]
		var b := ring[(edge + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		_nik_shell(width, edge)
	for edge in court.size():
		var a := court[edge]
		var b := court[(edge + 1) % court.size()]
		var width := kit_front_out(a, b, -_out(court, a, b))
		var bays := kit_rhythm(0.0, width, NIK_COURT_BAYS[edge])
		_wall(a, b, _g - 0.6, _g + NIK_TOP, _b, NIK_PLASTER)
		kit_flat(width)
		kit_panes(bays, [_g + 2.55, _g + 6.45, _g + 10.55], 1.45, 2.38, PAL_GLASS_DARK)
		kit_panes(bays, [_g + 16.5], 1.22, 1.46, PAL_GLASS_DARK)


## Keep the courts open to the sky and carry the main cornice continuously around the outer plan.
func _nik_roof(ring: PackedVector2Array, court: PackedVector2Array) -> void:
	_mode = M_STONE
	_cap_holes(ring, [court], _g + NIK_TOP - 0.08, NIK_ROOF)
	kit_cornice_ring(ring, _g + 15.45, PAL_CREAM_STONE, 0.31, 0.42)
	kit_ledge_ring(ring, _g + NIK_TOP - 0.1, 0.18, NIK_ROOF, 0.12)


## Keep the arched passages and use pale casements on the sides facing the streets.
func _nik_shell(width: float, edge: int) -> void:
	var arcade := edge in NIK_ARCADES
	var top := _g + NIK_TOP
	if arcade:
		_nik_arcades(width)
		_wall(_w(0.0, 0.0), _w(width, 0.0), _g + NIK_ARCADE_TOP, top, _b, NIK_PLASTER)
	else:
		_wall(_w(0.0, 0.0), _w(width, 0.0), _g - 0.6, _g + NIK_BASE, _b, PAL_GREY_GRANITE)
		_wall(_w(0.0, 0.0), _w(width, 0.0), _g + NIK_BASE, top, _b, NIK_PLASTER)
	var street := edge in [0, 6, 14, 15, 17, 21, 24, 29, 31, 33]
	if street:
		kit_ledge(0.035, width - 0.035, _g - 0.05, 0.34, NIK_PLINTH, 0.15)
		kit_shade(0.035, width - 0.035, _g + 15.01, 0.19, NIK_ACCENT)
		kit_shade(0.035, width - 0.035, _g + 5.47, 0.18, NIK_PLASTER)
	kit_flat(width)
	if edge == NIK_PORTAL:
		_nik_portal(width)
		return
	if edge in NIK_WING_ENDS:
		var arch_at_start := edge == NIK_WING_ENDS[0]
		var start := 3.3 if arch_at_start else 0.0
		var end := width if arch_at_start else width - 3.4
		var arch_u := 1.65 if arch_at_start else width - 1.7
		var bays := kit_rhythm(start + 0.5, end - 0.5, NIK_WING_BAYS)
		kit_casements(bays, [_g + 2.55, _g + 6.45, _g + 10.55], 2.4, 0.725,
				NIK_FRAME, PAL_GLASS_DARK, Bars.CROSS, false, NIK_ACCENT)
		kit_casements(bays, [_g + 16.5], 1.48, 0.6, NIK_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
		for i in range(1, bays.size()):
			var u := lerpf(bays[i - 1], bays[i], 0.5)
			kit_ledge(u - 0.14, u + 0.14, _g + NIK_BASE, 13.47, PAL_CREAM_STONE, 0.09)
		kit_panes(bays, [_g + 0.4], 1.02, 0.72, PAL_GLASS_DARK)
		kit_door(arch_u, _g + 0.03, 4.0, 1.07, PAL_CREAM_STONE, PAL_BRONZE, true)
		return
	var bays := kit_rhythm(0.36, width - 0.36, NIK_BAYS.get(edge, []))
	var sills := [_g + 6.45, _g + 10.55]
	if not arcade:
		sills.push_front(_g + 2.55)
		kit_panes(bays, [_g + 0.4], 0.99, 0.69, PAL_GLASS_DARK)
	if street or arcade:
		var bars := Bars.NONE if edge == 24 else Bars.CROSS
		var attic_bars := Bars.NONE if edge == 24 else Bars.MULLION
		kit_casements(bays, sills, 2.38, 0.74, NIK_FRAME, PAL_GLASS_DARK, bars, false)
		kit_casements(bays, [_g + 16.5], 1.46, 0.61, NIK_FRAME, PAL_GLASS_DARK, attic_bars, false)
	else:
		kit_panes(bays, sills, 1.48, 2.38, PAL_GLASS_DARK)
		kit_panes(bays, [_g + 16.5], 1.22, 1.46, PAL_GLASS_DARK)


## The three arches on each forecourt return have open spandrels and shaded reveals. A wall
## sits behind them in the wing so the passage reads from the street and from the court.
func _nik_arcades(width: float) -> void:
	var floor_y := _g - 0.6
	var spring := _g + 2.55
	var top := _g + NIK_ARCADE_TOP
	var depth := 1.4
	var radius := 1.18
	var cursor := 0.0
	_wall(_w(0.0, -depth), _w(width, -depth), floor_y, top, _b, NIK_PLASTER.darkened(0.28))
	_soffit(_urect(0.0, width, -depth, 0.0), top, NIK_PLASTER.darkened(0.16))
	for u: float in kit_rhythm(0.0, width, NIK_BAYS[1]):
		var left := u - radius
		var right := u + radius
		_wall(_w(cursor, 0.0), _w(left, 0.0), floor_y, top, _b, NIK_PLASTER)
		_o -= _b * 0.1
		_arch(left, right, 0.1, spring, top, NIK_PLASTER)
		_o += _b * 0.1
		_wall(_w(left, 0.0), _w(left, -depth), floor_y, spring, _a, PAL_CREAM_STONE)
		_wall(_w(right, 0.0), _w(right, -depth), floor_y, spring, -_a, PAL_CREAM_STONE)
		var prev := Vector2(left, spring)
		var inward := Vector3(_b.x, 0.0, _b.y) * -depth
		for step in range(1, 6):
			var angle := PI * (1.0 - float(step) / 5.0)
			var next := Vector2(u + cos(angle) * radius, spring + sin(angle) * radius)
			var a := _w(prev.x, 0.0)
			var b := _w(next.x, 0.0)
			var p := Vector3(a.x, prev.y, a.y)
			var q := Vector3(b.x, next.y, b.y)
			_quad(p, q, q + inward, p + inward, inward.cross(q - p).normalized(), PAL_CREAM_STONE)
			prev = next
		cursor = right
	_wall(_w(cursor, 0.0), _w(width, 0.0), floor_y, top, _b, NIK_PLASTER)


## Three bronze arches sit beneath the giant order. The short pediment sits over the
## attic instead of copying the tall pitch of a freestanding portico.
func _nik_portal(width: float) -> void:
	var centre := width * 0.5
	var bays := kit_rhythm(0.025, width - 0.025, NIK_PORTAL_BAYS)
	for u: float in bays:
		kit_door(u, _g + 0.09, 3.72, 1.13, PAL_CREAM_STONE, PAL_BRONZE, true)
		_kquad(u - 0.49, u + 0.49, _g + 3.04, _g + 3.56, 0.11, PAL_BRONZE, M_PAVILION)
	kit_casements(bays, [_g + 6.25, _g + 10.42], 2.62, 0.85, NIK_FRAME, PAL_GLASS_DARK, Bars.CROSS)
	kit_casements(bays, [_g + 16.5], 1.12, 0.85, NIK_FRAME, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_shade(centre - 7.65, centre + 7.65, _g + 4.32, 0.18, NIK_ACCENT)
	kit_ledge(centre - 7.65, centre + 7.65, _g + 4.32, 0.26, PAL_CREAM_STONE, 0.88)
	kit_colonnade(centre - 6.75, centre + 6.75, 4, 0.17, _g + 4.58, _g + 15.12,
			PAL_WHITE_STONE, 0.53)
	kit_cornice(centre - 7.42, centre + 7.42, _g + 15.12, PAL_CREAM_STONE, 0.28, 0.84)
	kit_ledge(centre - 8.35, centre + 8.35, _g + 17.68, 0.17, PAL_CREAM_STONE, 0.46)
	kit_face(-2.8)
	kit_pediment(centre, 8.35, _g + 17.85, 2.65, PAL_CREAM_STONE, NIK_ROOF,
			3.26, NIK_PLASTER.darkened(0.07))
	kit_face(0.0)
	var cell := 0.19
	for row in NIK_EAGLE.size():
		var y := _g + 19.73 - float(row + 1) * cell
		var pixels: String = NIK_EAGLE[row]
		var start := -1
		for i in range(pixels.length() + 1):
			if i < pixels.length() and pixels[i] == "#":
				if start < 0:
					start = i
			elif start >= 0:
				var u0 := centre + (float(start) - 4.5) * cell
				var u1 := centre + (float(i) - 4.5) * cell
				_kquad(u0, u1, y, y + cell, 0.52, PAL_WHITE_STONE)
				start = -1


# --- Filharmonia Narodowa and Teatr Polski ----------------------------------------------------

## The Sejm (Sejm RP; Skórewicz and Pniewski, 1925-1928): the mass of the complex stays LoD2's (a
## kept skin); the model adds the plenary hall's colonnade, the famous semicircle. The mapped
## outline of the hall is an arc 21.75 m in radius (fitted), bulging south toward Wiejska.
## The model puts a stone plinth ring, fifteen columns under a curved entablature, and a cornice
## at the eave round that arc. Spec docs/landmarks/specs/sejm.md.
## Frame: origin at the arc's centre, u south (the axis of the bulge), +v west; a point at angle
## t off the axis and radius r is (r cos t, r sin t).
const SEJM := Vector2(277.1, 967.5)
const SEJM_R := 21.75
const SEJM_WALL := Color("#e2e0d8")
const SEJM_TRIM := Color("#efece2")
const SEJM_BASE := Color("#b4b0a4")
const SEJM_DARK := Color("#3a3d40")


## One slice of the arc: the ring between radii r0 and r1 from angle t0 to t1 (degrees), as a
## prism between two heights.
func _sejm_slice(t0: float, t1: float, r0: float, r1: float, y0: float, y1: float, col: Color, top: Color) -> void:
	var pts := PackedVector2Array()
	for t: float in [t0, t1]:
		pts.append(_w(r1 * cos(deg_to_rad(t)), r1 * sin(deg_to_rad(t))))
	for t: float in [t1, t0]:
		pts.append(_w(r0 * cos(deg_to_rad(t)), r0 * sin(deg_to_rad(t))))
	_prism(pts, y0, y1, col, top, M_STONE, M_STONE)


func _build_sejm(_site: Dictionary) -> void:
	_o = SEJM
	_a = Vector2(0.0, 1.0)
	_b = Vector2(-_a.y, _a.x)  # (-1, 0)
	_g = map.terrain_height(_w(SEJM_R, 0.0).x, _w(SEJM_R, 0.0).y)
	var g := _g
	_mode = M_STONE
	var half := 84.0  # the colonnade spans 168 degrees of the arc
	var step := 12.0
	var n := int(half * 2.0 / step)  # 14 bays, 15 columns
	# the plinth ring and a step, then the entablature and the eave cornice, in 12-degree slices
	for k in n:
		var t0 := -half + step * k
		var t1 := t0 + step
		_sejm_slice(t0, t1, SEJM_R - 0.4, SEJM_R + 3.0, g - 0.6, g + 0.9, SEJM_BASE, SEJM_BASE.lightened(0.05))
		_sejm_slice(t0, t1, SEJM_R - 0.4, SEJM_R + 2.6, g + 9.4, g + 10.9, SEJM_TRIM, SEJM_TRIM.lightened(0.03))
		_sejm_slice(t0, t1, SEJM_R - 0.4, SEJM_R + 0.25, g + 10.9, g + 16.2, SEJM_WALL, SEJM_WALL)  # the attic wall
		_sejm_slice(t0, t1, SEJM_R - 0.2, SEJM_R + 0.9, g + 16.2, g + 17.2, SEJM_TRIM, SEJM_TRIM.lightened(0.03))
	# the colonnade
	for k in n + 1:
		var t := deg_to_rad(-half + step * k)
		_column(( SEJM_R + 1.6) * cos(t), (SEJM_R + 1.6) * sin(t), 0.5, g + 0.9, g + 9.4, SEJM_TRIM)
	# the door in the middle bay, dark between the columns
	_mode = M_GLASS
	var d0 := deg_to_rad(-6.0)
	var d1 := deg_to_rad(6.0)
	_wall(_w(SEJM_R * cos(d0), SEJM_R * sin(d0)), _w(SEJM_R * cos(d1), SEJM_R * sin(d1)), g + 0.9, g + 6.4, _a, SEJM_DARK)
	_mode = M_STONE
	# the car meets the plinth along the arc
	var ring := PackedVector2Array()
	for k in n + 1:
		var t := deg_to_rad(-half + step * k)
		ring.append(_w((SEJM_R + 3.0) * cos(t), (SEJM_R + 3.0) * sin(t)))
	_collide(ring)


# --- WTS DeSki: the tennis club with the padel courts (F, 2026-11-01) -----------------------------

# --- WTS DESKA, Zaruskiego 8 (docs/landmarks/specs/deski.md) ----------------------------------

const DESKI_ORIGIN := Vector2(1613.4, 1229.1)
const DESKI_AXIS := Vector2(0.88, -0.475)
const DESKI_CLUB := [1614.4, 1230.9, 1626.1, 1252.4, 1606.2, 1262.8, 1594.1, 1240.0, 1610.4, 1231.5, 1611.0, 1232.6]
const DESKI_ANNEX := [1607.2, 1280.1, 1619.2, 1273.6, 1627.3, 1288.6, 1626.2, 1289.2, 1628.1, 1292.7, 1617.3, 1298.5]
const DESKI_SHED := [1688.5, 1290.9, 1678.9, 1302.1, 1674.1, 1298.0, 1683.8, 1286.8]
const DESKI_CLUB_H := 9.6
const DESKI_HALL_H := 8.8
const DESKI_HALL_WALL := Color("#c2c9cb")
const DESKI_HALL_ROOF := Color("#b9c5d1")
const DESKI_BRICK := Color("#855c50")
## F's photo of the entrance (2026-12-18): dark stained timber boards over a grey rendered ground floor.
const DESKI_TIMBER := Color("#4d3a2f")
const DESKI_RENDER := Color("#8d9293")
const DESKI_DOME := Color("#efebdb")
const DESKI_CLAY := Color("#ad6449")
const DESKI_PADEL_BLUE := Color("#3a3f44")
const DESKI_LINE := Color("#f1efe6")
const DESKI_FRAME := Color("#252f38")
const DESKI_SHIRTS := [Color("#e8e04a"), Color("#ef5a8a"), Color("#f4f4f0"), Color("#3fb6a8"), Color("#ff8a2a"), Color("#8a6ae0")]
const DESKI_SKIN := Color("#d9a984")


func _find_deski() -> void:
	# Only the replaced roofs and nearby LoD2 run centres, clear of the garden sheds.
	kit_front(DESKI_ORIGIN, DESKI_ORIGIN + DESKI_AXIS)
	var hall := _urect(-0.7, 75.0, -0.6, 40.6)
	var club := _grown(_pts(DESKI_CLUB), 1.6)
	var annex := _grown(_pts(DESKI_ANNEX), 1.5)
	_add_site("deski", [hall, club, annex, _grown(_pts(DESKI_SHED), 1.0)])
	sites[-1]["box"] = Rect2(1580.0, 1158.0, 123.0, 182.0)
	for u: float in [18.0, 39.0, 60.0]:
		tree_free.append([_w(u, 20.0), 16.0])
	for u: float in [31.0, 54.0]:
		tree_free.append([_w(u, -19.0), 15.0])
	tree_free.append([_w(27.0, 53.0), 11.0])
	# The garden (F's photos and the 3D view, 2026-12-18; ground: tools/deska_ground.py). The scan's
	# saplings on the new walk and in the hedge line go; the ones along the hall wall become the
	# lawn's tall narrow poplars; the car park's become full trees in their grass islands.
	for at: Vector2 in [Vector2(9.3, 64.2), Vector2(16.4, 63.9), Vector2(23.2, 62.0), Vector2(-3.8, 61.2),
			Vector2(-12.1, 71.4)]:
		tree_free.append([_w(at.x, at.y), 0.6])
	for at: Vector2 in [Vector2(2.6, 42.0), Vector2(9.8, 41.6), Vector2(20.0, 41.7), Vector2(31.1, 42.4),
			Vector2(36.9, 42.3), Vector2(45.5, 41.5)]:
		tree_set.append([_w(at.x, at.y), 0.6, 18.5 + fmod(at.x, 3.0), 2.2, 7])  # map_builder TreeKind.POPLAR
	for t: Array in [[5.9, 84.0, 16.0, 4.6], [-11.6, 70.6, 15.0, 4.2], [24.7, 67.4, 14.0, 3.8],
			[33.8, 79.6, 18.0, 5.0]]:
		tree_set.append([_w(t[0], t[1]), 0.6, t[2], t[3], 0])  # TreeKind.LIME


func _build_deski(_site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(DESKI_ORIGIN, DESKI_ORIGIN + DESKI_AXIS)
	var hall := _urect(0.0, 74.2, 0.0, 39.9)
	_g = _ground_under(hall)
	_prism(hall, _g - 0.7, _g + DESKI_HALL_H, DESKI_HALL_WALL, Color.TRANSPARENT)
	_gable(-0.2, 74.4, 19.95, 20.15, _g + DESKI_HALL_H, 1.2, DESKI_HALL_WALL, DESKI_HALL_ROOF)
	_collide(hall)
	for i in 9:
		var u := 5.5 + i * 7.9
		var a := _w(u - 0.25, 19.7)
		var b := _w(u + 0.25, 19.7)
		var c := _w(u + 0.25, 23.3)
		var d := _w(u - 0.25, 23.3)
		var high := _g + DESKI_HALL_H + 1.27
		_quad(Vector3(a.x, high, a.y), Vector3(b.x, high, b.y), Vector3(c.x, high - 0.20, c.y),
				Vector3(d.x, high - 0.20, d.y), Vector3.UP, Color("#71828f"))

	var club := kit_ccw(_pts(DESKI_CLUB))
	var gc := _ground_under(club)
	_prism(club, gc - 0.55, gc + DESKI_CLUB_H, DESKI_TIMBER, Color("#727b81"))
	_collide(club)
	_parapet(club, gc + DESKI_CLUB_H, 0.42, Color("#b5b7b4"))
	for at: Vector2 in [Vector2(-14.0, 13.0), Vector2(-8.0, 20.0), Vector2(-9.2, 9.0)]:
		_lbox(at.x, at.y, 1.8, 3.2, gc + DESKI_CLUB_H, gc + DESKI_CLUB_H + 0.85, Color("#9aa1a2"))
	_lbox(-11.0, 16.5, 6.2, 0.55, gc + DESKI_CLUB_H, gc + DESKI_CLUB_H + 0.56, Color("#b5b9b9"))
	_lbox(-14.5, 9.5, 0.60, 7.4, gc + DESKI_CLUB_H, gc + DESKI_CLUB_H + 0.48, Color("#b5b9b9"))

	var annex := kit_ccw(_pts(DESKI_ANNEX))
	var ga := _ground_under(annex)
	_prism(annex, ga - 0.55, ga + 3.7, Color("#88746c"), Color("#815657"))
	_hip(-25.0, 53.2, 6.6, 10.5, ga + 3.7, 0.85, Color("#815657"))
	_collide(annex)
	var shed := kit_ccw(_pts(DESKI_SHED))
	var gs := _ground_under(shed)
	_prism(shed, gs - 0.45, gs + 3.1, Color("#777873"), Color("#939b9c"))
	_collide(shed)

	# The balloon's base follows the three clay-pitch footprints, not the mapped hall.
	var balloon := _urect(15.0, 72.0, -37.0, -2.0)
	var gd := _ground_under(balloon)
	_prism(balloon, gd - 0.55, gd + 1.0, DESKI_BRICK, Color.TRANSPARENT)
	_deski_balloon(gd + 1.0)
	_collide(balloon)
	var clay := _urect(-20.0, 13.0, -35.0, -18.0)
	var gt := _ground_under(clay)
	_prism(clay, gt - 0.3, gt + 0.13, DESKI_CLAY, DESKI_CLAY)
	_gable(-20.0, 13.0, -26.5, 8.5, gt + 4.0, 1.5, Color("#a7a99d"), Color("#c4c5b6"))

	var terrace := _urect(-19.0, -14.3, 42.5, 64.5)
	var gy := _ground_under(terrace)
	_prism(terrace, gy - 0.35, gy + 0.25, Color("#836a53"), Color("#a1876b"))
	_lbox(-16.65, 53.5, 2.45, 11.25, gy + 3.0, gy + 3.26, DESKI_DOME, M_STONE, DESKI_DOME)
	for v: float in [43.0, 49.8, 57.2, 64.0]:
		_prism(_rect(-14.45, v, 0.065, 0.065), gy + 0.2, gy + 3.0, DESKI_FRAME, Color.TRANSPARENT)
		for side: float in [-1.0, 1.0]:
			_lbox(-16.65 + side * 1.3, v, 0.85, 0.035, gy + 3.26, gy + 3.28, Color("#c5c7bb"))

	_no_roof = true
	# The car park, the lawn, the walk and the hedges are the map's (tools/deska_ground.py, F
	# 2026-12-18): this site no longer draws its own grey apron and bays over them.
	for u: float in [25.1, 42.7, 60.3]:
		_lbox(u, -19.5, 8.1, 15.0, gd - 0.38, gd + 0.06, DESKI_CLAY, M_STONE, DESKI_CLAY)
	_deski_parking_and_courts()
	_collide(_rect(0.0, 0.0, 10.3, 5.3))
	_g = _ground_under(hall)
	_deski_hall_facades(hall, _g)
	_deski_club_facades(club, gc)
	_deski_club_stair(gc)


## F's photo of the entrance: a black steel stair runs up beside the hall wall to the timber upper
## floor, on a landing against the clubhouse front. Eight treads, two stringers, a rail each side.
func _deski_club_stair(ground: float) -> void:
	kit_front(DESKI_ORIGIN, DESKI_ORIGIN + DESKI_AXIS)
	var top := ground + 3.8
	var v0 := 36.4
	var v1 := 28.3
	_lbox(-1.05, 27.4, 0.75, 0.9, top - 0.18, top, DESKI_FRAME, M_STONE)
	for side: float in [-0.65, 0.65]:
		var a := _w(-1.05 + side, v0)
		var b := _w(-1.05 + side, v1)
		_beam(Vector3(a.x, ground, a.y), Vector3(b.x, top, b.y), 0.16, DESKI_FRAME)
		_beam(Vector3(a.x, ground + 1.0, a.y), Vector3(b.x, top + 1.0, b.y), 0.05, DESKI_FRAME)
		_beam(Vector3(a.x, ground, a.y), Vector3(a.x, ground + 1.0, a.y), 0.05, DESKI_FRAME)
	for k in 8:
		var t := (k + 0.5) / 8.0
		_lbox(-1.05, lerpf(v0, v1, t), 0.6, 0.16, ground + t * 3.8 - 0.05, ground + t * 3.8, Color("#5d6266"), M_STONE)


func _deski_hall_facades(hall: PackedVector2Array, ground: float) -> void:
	var rhythms := {
		0: [-2, 1, -2, 1, -4, 1, -2],
		1: [-1, 2, 2, -2],
		2: [-2, 1, -2, 1, -4, 1, -2],
		3: [-1, 2, 2, -2],
	}
	_g = ground
	for i in hall.size():
		var a := hall[i]
		var b := hall[(i + 1) % hall.size()]
		var width := kit_front_out(a, b, _out(hall, a, b))
		kit_night("industrial")
		kit_flat(0.0)
		kit_shade(0.0, width, ground + DESKI_HALL_H, 0.48, DESKI_HALL_WALL)
		_kquad(0.0, width, ground + 0.12, ground + 1.13, 0.035, Color("#777b79"))
		var cols := kit_rhythm(0.7, width - 0.7, rhythms[i])
		for u: float in cols:
			var hw := 2.4 if width < 50.0 else 2.1
			kit_ribbon(u - hw, u + hw, ground + 5.7, 1.12, 1.7, DESKI_FRAME, Color("#758c9b"))
		if i == 2:
			kit_casement(width * 0.76, ground + 0.12, 2.9, 1.35, DESKI_FRAME,
					Color("#576674"), Bars.MULLION, false)


func _deski_club_facades(club: PackedVector2Array, ground: float) -> void:
	_g = ground
	for i in club.size():
		var a := club[i]
		var b := club[(i + 1) % club.size()]
		if a.distance_to(b) < 10.0:
			continue
		var out := _out(club, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("industrial")
		kit_flat(0.0)
		kit_shade(0.0, width, ground + DESKI_CLUB_H, 0.42, DESKI_TIMBER)
		var entry := out.dot(Vector2(0.48, 0.88)) > 0.85
		var rhythm := [1, 2, 2, -1, 1] if entry else [1, 1, -2, 2]
		var cols := kit_rhythm(0.4, width - 0.4, rhythm)
		# the grey rendered ground floor under the timber (F's photo), 0.025 off the wall; on the
		# entry side it stops at the shopfronts, whose frames and fascias sit at 0.03 (a band across
		# them would share their plane: check_mesh_quality's z-fight probe)
		var gaps: Array[float] = [0.0]
		if entry:
			for j in cols.size():
				var hw0 := 1.7 if j == 1 or j == 2 else 0.94
				gaps.append_array([cols[j] - hw0 - 0.1, cols[j] + hw0 + 0.1])
		gaps.append(width)
		for k in range(0, gaps.size(), 2):
			if gaps[k + 1] - gaps[k] > 0.05:
				_kquad(gaps[k], gaps[k + 1], ground + 0.04, ground + 3.55, 0.025, DESKI_RENDER)
		kit_joints(0.18, width - 0.18, ground + 3.64, ground + 8.93, 0.68, 10.0, DESKI_TIMBER)
		kit_casements(cols, [ground + 5.05], 2.37, 1.18, DESKI_FRAME,
				Color("#6f8793"), Bars.TEE, false)
		if entry:
			for j in cols.size():
				var u: float = cols[j]
				var hw := 1.7 if j == 1 or j == 2 else 0.94
				kit_shopfront(u, ground + 0.12, ground + 2.75, hw, DESKI_FRAME, Color("#6f8793"),
						DESKI_RENDER.darkened(0.22))
			kit_lobby(cols[1] - 1.54, cols[1] + 1.01, 2.64, Color("#e9b87f"))
			_kquad(width * 0.5 - 3.3, width * 0.5 + 3.3, ground + 9.69, ground + 11.37, 0.16, DESKI_FRAME)
			_club_letters("DESKA", width * 0.50, ground + 9.85, 0.19, Color("#69dff2"))


## Lit lettering on the same mesh as the pavilion wall.
func _club_letters(word: String, centre: float, y: float, pixel: float, col: Color) -> void:
	var cursor := centre - PixelFont.width(word) * pixel * 0.5
	for letter in word:
		var pixels := PixelFont.pixels(letter)
		var width := PixelFont.char_width(letter)
		for row in PixelFont.ROWS:
			var first := -1
			for column in width + 1:
				if pixels.has(Vector2i(column, row)):
					if first < 0:
						first = column
				elif first >= 0:
					var bottom := y + (PixelFont.BODY + 6 - row) * pixel
					_kquad(cursor + first * pixel, cursor + column * pixel, bottom, bottom + pixel, 0.19, col, M_LAMP)
					first = -1
		cursor += (width + PixelFont.GAP) * pixel


func _deski_parking_and_courts() -> void:
	kit_front(DESKI_ORIGIN, DESKI_ORIGIN + DESKI_AXIS)
	_no_roof = true
	var g := _ground_under(_urect(-20.0, 13.0, -35.0, -18.0))
	for u: float in [-19.5, 12.5]:
		for v: float in [-34.5, -18.5]:
			_prism(_rect(u, v, 0.10, 0.10), g, g + 4.0, DESKI_FRAME, Color.TRANSPARENT)
	for v: float in [-31.98, -21.02]:
		_club_ground(Rect2(-15.38, v, 23.76, 0.11), DESKI_LINE, 0.2)
	for u: float in [-15.38, 8.38]:
		_club_ground(Rect2(u, -31.87, 0.11, 10.85), DESKI_LINE, 0.2)

	var at := _w(27.0, 53.0)
	kit_front(at, at + DESKI_AXIS)
	# The lawn rises across the court. Level the playing surface and sink its
	# foundation into the lowest edge instead of burying one service box.
	var court_y := -INF
	var footing := INF
	for u: float in [-10.3, 0.0, 10.3]:
		for v: float in [-5.3, 0.0, 5.3]:
			var p := _w(u, v)
			var level: float = map.terrain_height(p.x, p.y)
			court_y = maxf(court_y, level)
			footing = minf(footing, level)
	_deski_padel(court_y, footing - 0.2, 0)
	# F's photos: four black swan-neck floodlights outside the corners, each rising straight, then
	# arching in over the court to a flat head that faces down onto the play.
	var lamp := Color("#fff0cf")
	for su: float in [-1.0, 1.0]:
		for sv: float in [-1.0, 1.0]:
			var p := _w(su * 10.9, sv * 6.4)
			var foot: float = map.terrain_height(p.x, p.y)
			var pts: Array[Vector3] = []
			for k in 4:
				# straight to 4.6 m, then a quarter arc of 1.6 m radius leaning in across v (two chords)
				var t := maxf(0.0, (k - 1) / 2.0)
				var ang := t * PI * 0.5
				var lean := (1.0 - cos(ang)) * 1.6
				var up := (court_y + 4.6 - foot) * minf(1.0, k / 1.0) + sin(ang) * 1.6
				var q := _w(su * 10.9, sv * (6.4 - lean))
				pts.append(Vector3(q.x, foot + up, q.y))
			for k in 3:
				_beam(pts[k], pts[k + 1], 0.11, DESKI_FRAME)
			var head_v := sv * (6.4 - 1.6 - 0.35)
			_prism(_rect(su * 10.9, head_v, 0.22, 0.42), pts[3].y - 0.12, pts[3].y + 0.02, DESKI_FRAME,
					DESKI_FRAME)
			_prism(_rect(su * 10.9, head_v, 0.18, 0.36), pts[3].y - 0.16, pts[3].y - 0.12, lamp, lamp,
					M_LAMP, M_LAMP)
	_no_roof = false


## A low elliptical barrel with the last bays rolling down towards the end walls.
func _deski_balloon(spring: float) -> void:
	var sections := [Vector3(15.0, 0.74, 0.51), Vector3(16.5, 0.91, 0.79),
		Vector3(19.0, 0.99, 0.96), Vector3(22.0, 1.0, 1.0), Vector3(65.0, 1.0, 1.0),
		Vector3(68.0, 0.99, 0.96), Vector3(70.5, 0.91, 0.79), Vector3(72.0, 0.74, 0.51)]
	var previous: Array[Vector3] = []
	for section: Vector3 in sections:
		var arc: Array[Vector3] = []
		for j in 17:
			var angle := PI * float(j) / 16.0
			var p := _w(section.x, -19.5 - 17.5 * section.y * cos(angle))
			arc.append(Vector3(p.x, spring + 10.1 * section.z * sin(angle), p.y))
		for j in 16:
			if not previous.is_empty():
				var normal := (previous[j] - arc[j]).cross(arc[j + 1] - arc[j]).normalized()
				_quad(previous[j], arc[j], arc[j + 1], previous[j + 1], normal, DESKI_DOME)
			if section.x == 15.0 or section.x == 72.0:
				var foot := arc[j]
				foot.y = spring
				var next_foot := arc[j + 1]
				next_foot.y = spring
				var dir := -_a if section.x == 15.0 else _a
				var out := Vector3(dir.x, 0.0, dir.y)
				if j < 15:
					_club_triangle(foot, next_foot, arc[j + 1], out, DESKI_DOME)
				if j > 0:
					_club_triangle(foot, arc[j + 1], arc[j], out, DESKI_DOME)
		previous = arc
	for edge: float in [-1.0, 1.0]:
		for j in [0, 1, 5, 6]:
			var s0: Vector3 = sections[j]
			var s1: Vector3 = sections[j + 1]
			var a := _w(s0.x, -19.5 + edge * 17.5)
			var b := _w(s1.x, -19.5 + edge * 17.5)
			var c := _w(s1.x, -19.5 + edge * s1.y * 17.5)
			var d := _w(s0.x, -19.5 + edge * s0.y * 17.5)
			if not b.is_equal_approx(c):
				_club_triangle(Vector3(a.x, spring, a.y), Vector3(b.x, spring, b.y),
						Vector3(c.x, spring, c.y), Vector3.UP, DESKI_BRICK)
			if not a.is_equal_approx(d):
				_club_triangle(Vector3(a.x, spring, a.y), Vector3(c.x, spring, c.y),
						Vector3(d.x, spring, d.y), Vector3.UP, DESKI_BRICK)


func _club_triangle(a: Vector3, b: Vector3, c: Vector3, normal: Vector3, colour: Color) -> void:
	_tri(a, b, c, normal, colour, Vector2(-1.0, -1.0), Vector2(-1.0, -1.0), Vector2(-1.0, -1.0), -1.0)


## Drape sports ground and paint onto the same terrain as the city.
func _club_ground(area: Rect2, colour: Color, lift := 0.08) -> void:
	var nx := maxi(1, ceili(area.size.x / 9.0))
	var nz := maxi(1, ceili(area.size.y / 9.0))
	var step := area.size / Vector2(nx, nz)
	for j in nz:
		for i in nx:
			var low := area.position + Vector2(i, j) * step
			var ring := _rect(low.x + step.x * 0.5, low.y + step.y * 0.5, step.x * 0.5, step.y * 0.5)
			var verts: Array[Vector3] = []
			for p in ring:
				verts.append(Vector3(p.x, map.terrain_height(p.x, p.y) + lift, p.y))
			_quad(verts[0], verts[1], verts[2], verts[3], Vector3.UP, colour)


# --- Przystań Warszafka (docs/landmarks/specs/plaza_przystan.md) -----------------------------

const PLAZA_ORIGIN := Vector2(1472.0, 933.0)
const PLAZA_AXIS := Vector2(0.855, -0.519)
const PLAZA_BAR := [1478.6, 922.3, 1482.4, 928.3, 1484.2, 931.5, 1465.6, 942.7, 1462.4, 937.4, 1460.0, 933.5]
const PLAZA_KIOSK := [1491.7, 913.2, 1498.8, 909.0, 1502.4, 914.7, 1501.2, 915.4, 1500.4, 915.9, 1503.2, 920.8,
		1500.8, 922.2, 1499.3, 923.0, 1491.5, 925.8, 1486.8, 917.4, 1492.3, 914.2]
const PLAZA_WALL := Color("#a98160")
const PLAZA_ROOF := Color("#687685")
const PLAZA_FRAME := Color("#282b2a")
const PLAZA_SAND := Color("#ecddbb")
const PLAZA_DECK := Color("#a87d5d")
const PLAZA_WHITE := Color("#efeadd")


func _find_plaza_przystan() -> void:
	_add_site("plaza_przystan", [_grown(_pts(PLAZA_BAR), 1.4), _grown(_pts(PLAZA_KIOSK), 1.1)])
	sites[-1]["box"] = Rect2(1456.0, 902.0, 89.0, 106.0)
	kit_front(PLAZA_ORIGIN, PLAZA_ORIGIN + PLAZA_AXIS)
	for at: Vector2 in [Vector2(0, 23), Vector2(24, 25), Vector2(20, 52), Vector2(0, 48), Vector2(8, 72)]:
		tree_free.append([_w(at.x, at.y), 11.0])


func _build_plaza_przystan(_site: Dictionary) -> void:
	_mode = M_STONE
	kit_front(PLAZA_ORIGIN, PLAZA_ORIGIN + PLAZA_AXIS)
	var bar := _urect(-10.85, 10.85, -5.7, 5.3)
	var gb := _ground_under(bar)
	_prism(bar, gb - 0.6, gb + 3.35, PLAZA_WALL, Color.TRANSPARENT)
	_gable(-11.05, 11.05, -0.2, 5.7, gb + 3.35, 1.1, PLAZA_WALL, PLAZA_ROOF)
	_collide(bar)
	var kiosk := kit_ccw(_pts(PLAZA_KIOSK))
	var gk := _ground_under(kiosk)
	_prism(kiosk, gk - 0.6, gk + 3.35, PLAZA_WALL, PLAZA_ROOF)
	var kiosk_top := _urect(24.8, 33.1, -5.4, 4.4)
	_prism(kiosk_top, gk + 3.35, gk + 3.78, PLAZA_ROOF.darkened(0.13), PLAZA_ROOF)
	_collide(kiosk)

	_no_roof = true
	# One connected sand bed. The mapped rectangles are the lines of play within it.
	_club_ground(Rect2(-12.0, 8.0, 50.0, 50.0), PLAZA_SAND, 0.14)
	_club_ground(Rect2(-13.3, 58.0, 46.8, 23.0), PLAZA_SAND, 0.14)
	_club_ground(Rect2(3.0, 81.0, 24.0, 8.0), PLAZA_SAND, 0.14)
	var upper_deck := _urect(-10.7, 36.5, 4.7, 10.2)
	var lower_deck := _urect(9.9, 18.3, 10.2, 56.0)
	var deck_y := _ground_under(upper_deck) + 0.48
	var deck_end := _w(14.1, 51.0)
	var tent_y: float = map.terrain_height(deck_end.x, deck_end.y) + 0.48
	_prism(upper_deck, deck_y - 0.75, deck_y, PLAZA_DECK.darkened(0.2), PLAZA_DECK)
	var deck_verts: Array[Vector3] = []
	for i in lower_deck.size():
		var p := lower_deck[i]
		deck_verts.append(Vector3(p.x, deck_y if i < 2 else tent_y, p.y))
	_quad(deck_verts[0], deck_verts[1], deck_verts[2], deck_verts[3], Vector3.UP, PLAZA_DECK)
	for u: float in [-5.8, 3.6, 23.0, 31.7]:
		_barge_umbrella(u, 7.4, deck_y, 1.45, PLAZA_WHITE)
	for v: float in [17.0, 28.0, 39.0]:
		_barge_umbrella(14.0, v, lerpf(deck_y, tent_y, (v - 10.2) / 45.8), 1.35, PLAZA_WHITE)
	for v: float in [14.0, 25.2, 36.4, 47.6]:
		var floor_y := lerpf(deck_y, tent_y, (v - 10.2) / 45.8)
		_lbox(17.9, v, 0.10, 0.10, floor_y, floor_y + 0.87, PLAZA_FRAME)
		var lamp := Color("#ffdda3")
		_prism(_rect(17.9, v, 0.13, 0.13), floor_y + 0.87, floor_y + 1.06, lamp, lamp, M_LAMP, M_LAMP)

	_plaza_courts()
	_no_roof = false
	var tent := _circle(deck_end, 3.6, 12)
	_prism(tent, tent_y + 2.35, tent_y + 2.62, PLAZA_WHITE, Color.TRANSPARENT)
	_pyramid(tent, tent_y + 2.62, tent_y + 3.85, PLAZA_WHITE)
	for i in range(0, tent.size(), 2):
		var local := _local(tent[i])
		_prism(_rect(local.x, local.y, 0.065, 0.065), tent_y - 0.08, tent_y + 2.35, PLAZA_WHITE, Color.TRANSPARENT)
	_plaza_facades(bar, kiosk, gb, gk)


func _plaza_facades(bar: PackedVector2Array, kiosk: PackedVector2Array, gb: float, gk: float) -> void:
	_g = gb
	for i in bar.size():
		var a := bar[i]
		var b := bar[(i + 1) % bar.size()]
		var width := kit_front_out(a, b, _out(bar, a, b))
		kit_night("public_dark")
		kit_flat(0.0)
		if i == 2:
			var cols := kit_rhythm(0.6, width - 0.6, [1, 2, 2, -1, 1])
			for j in cols.size():
				var u: float = cols[j]
				var hw := 2.4 if j == 1 or j == 2 else 1.1
				kit_shopfront(u, gb + 0.11, gb + 2.55, hw, PLAZA_FRAME, Color("#819097"), PLAZA_ROOF)
				if j == 1 or j == 2:
					kit_lobby(u - hw + 0.12, u + hw * 0.39, 2.45, Color("#e7b179"), true)
			_kquad(1.0, width - 1.0, gb + 2.62, gb + 3.87, 0.16, PLAZA_FRAME)
			_club_letters("PRZYSTAŃ WARSZAFKA", width * 0.5, gb + 2.75, 0.12, Color("#f5dbac"))
		else:
			kit_shade(0.0, width, gb + 3.35, 0.46, PLAZA_WALL)
			_kquad(0.0, width, gb + 0.05, gb + 0.65, 0.03, PLAZA_WALL.darkened(0.31))
			var rhythm := [1, -2, 1, -2, 1] if i == 3 else [1, -2, 1]
			kit_casements(kit_rhythm(0.5, width - 0.5, rhythm), [gb + 1.04], 1.43, 0.83,
					PLAZA_FRAME, Color("#819097"), Bars.MULLION, false)

	_g = gk
	for i in kiosk.size():
		var a := kiosk[i]
		var b := kiosk[(i + 1) % kiosk.size()]
		if a.distance_to(b) < 4.5:
			continue
		var out := _out(kiosk, a, b)
		var width := kit_front_out(a, b, out)
		kit_night("public_dark")
		kit_flat(0.0)
		kit_shade(0.0, width, gk + 3.35, 0.40, PLAZA_WALL)
		var cols := kit_rhythm(0.5, width - 0.5, [1, -1, 2, 1])
		kit_casements(cols, [gk + 1.1], 1.5, minf(0.57, width * 0.085),
				PLAZA_FRAME, Color("#819097"), Bars.MULLION, false)
		if out.dot(PLAZA_AXIS) > 0.8:
			kit_edge_line(Vector2(width * 0.5 - 0.23, gk + 2.98), Vector2(width * 0.5 + 0.23, gk + 2.98),
					Color("#ffcf91"), 0.18)


## The eight dark net lines visible across the mapped sand courts.
func _plaza_courts() -> void:
	for at: Vector2 in [Vector2(-6.8, 18.5), Vector2(5.3, 18.7), Vector2(-7.7, 40.1), Vector2(4.7, 40.6),
			Vector2(31.3, 18.5), Vector2(30.8, 38.9), Vector2(11.2, 76.0), Vector2(21.2, 78.2)]:
		var centre := _w(at.x, at.y)
		var g: float = map.terrain_height(centre.x, centre.y)
		var line := Color("#b9a781")
		for side: float in [-1.0, 1.0]:
			_club_ground(Rect2(at.x + side * 4.0 - 0.055, at.y - 8.0, 0.11, 16.0), line, 0.23)
			_club_ground(Rect2(at.x - 4.05, at.y + side * 8.0 - 0.055, 8.1, 0.11), line, 0.23)
			_prism(_rect(at.x + side * 4.3, at.y, 0.09, 0.09), g, g + 2.65, Color("#746858"), Color.TRANSPARENT)
		var a := _w(at.x - 4.3, at.y)
		var b := _w(at.x + 4.3, at.y)
		_wall(a, b, g + 1.64, g + 2.48, _b, Color("#3c4448"))
		_wall(a, b, g + 2.48, g + 2.57, _b, Color("#d8cfac"))

	var rail := Color("#696455")
	for edge: Vector4 in [Vector4(-12.0, 10.4, -12.0, 58.0), Vector4(37.8, 9.4, 37.8, 57.9),
			Vector4(-13.0, 58.0, -13.0, 80.9), Vector4(33.2, 58.0, 33.2, 81.0),
			Vector4(-13.0, 81.0, 3.0, 81.0), Vector4(3.0, 88.7, 27.0, 88.7)]:
		var a := _w(edge.x, edge.y)
		var b := _w(edge.z, edge.w)
		var n := ceili(a.distance_to(b) / 6.0)
		for i in n:
			var p := a.lerp(b, i / float(n))
			var q := a.lerp(b, (i + 1.0) / n)
			var y: float = map.terrain_height(p.x, p.y)
			var yy: float = map.terrain_height(q.x, q.y)
			var normal := Vector3(b.y - a.y, 0.0, a.x - b.x).normalized()
			_quad(Vector3(p.x, y + 0.52, p.y), Vector3(q.x, yy + 0.52, q.y),
					Vector3(q.x, yy + 0.83, q.y), Vector3(p.x, y + 0.83, p.y), normal, rail)
			var local := _local(p)
			_prism(_rect(local.x, local.y, 0.09, 0.09), y, y + 1.02, rail, Color.TRANSPARENT)


## One padel court in the current frame: 10 x 20 m of charcoal, white lines, glass back walls and
## glass on the first 4 m of the sides, a mesh fence between (posts and a top rail), the net.
func _deski_padel(g: float, footing: float, idx: int) -> void:
	_lbox(0.0, 0.0, 10.3, 5.3, footing, g + 0.04, DESKI_PADEL_BLUE.darkened(0.3), M_STONE, DESKI_PADEL_BLUE.darkened(0.3))
	# A dim spill on the playing surface sits below the four bright lamp heads.
	_prism(_rect(0.0, 0.0, 10.0, 5.0), g + 0.04, g + 0.06, DESKI_PADEL_BLUE,
			DESKI_PADEL_BLUE, M_MEMBRANE, M_MEMBRANE)
	var lc := DESKI_LINE
	for sv: float in [-1.0, 1.0]:
		_lbox(0.0, sv * 4.85, 9.9, 0.05, g + 0.06, g + 0.075, lc, M_STONE, lc)
	for su: float in [-1.0, 1.0]:
		_lbox(su * 9.85, 0.0, 0.05, 5.0, g + 0.06, g + 0.075, lc, M_STONE, lc)
		_lbox(su * 6.95, 0.0, 0.04, 4.9, g + 0.06, g + 0.075, lc, M_STONE, lc)
	_lbox(0.0, 0.0, 6.95, 0.04, g + 0.06, g + 0.075, lc, M_STONE, lc)
	# The net: black, a white tape, white padded posts.
	_lbox(0.0, 0.0, 0.03, 5.0, g + 0.15, g + 0.92, Color("#15171a"), M_STONE)
	_lbox(0.0, 0.0, 0.04, 5.0, g + 0.9, g + 0.95, DESKI_LINE, M_STONE)
	for sv: float in [-1.0, 1.0]:
		_lbox(0.0, sv * 5.15, 0.09, 0.09, g, g + 1.05, DESKI_LINE, M_STONE)
	# The cage (F's photos, 2026-12-18): panoramic glass you see straight through, so no glass
	# fill. The back walls and the sides' first 4 m are frameless panes, read from their black foot
	# rail, the thin joints every 2 m and a pale glint on each pane; above the back glass and along
	# the sides' middle 12 m, black steel mesh to 4 m: posts, rails and a few wires. The old deckchairs
	# moved to the lawn's own dressing (deska_garden.gd).
	var glint := Color("#d6e6ee")
	var mesh := Color("#1d2126")
	for su: float in [-1.0, 1.0]:
		_lbox(su * 10.1, 0.0, 0.06, 5.25, g, g + 0.12, DESKI_FRAME, M_STONE)
		for k in 6:
			var v := -5.0 + k * 2.0
			_lbox(su * 10.1, v, 0.035, 0.035, g, g + 4.0, DESKI_FRAME, M_STONE)
			if k == 1 or k == 3:
				_lbox(su * 10.12, v + 0.55, 0.012, 0.05, g + 0.5, g + 2.6, glint, M_STONE)
		_lbox(su * 10.1, 0.0, 0.05, 5.25, g + 2.96, g + 3.04, DESKI_FRAME, M_STONE)
		for y: float in [3.5, 4.0]:
			_lbox(su * 10.1, 0.0, 0.02, 5.2, g + y - 0.02, g + y + 0.02, mesh, M_STONE)
		for sv: float in [-1.0, 1.0]:
			_lbox(su * 8.0, sv * 5.2, 2.05, 0.06, g, g + 0.12, DESKI_FRAME, M_STONE)
			_lbox(su * 8.0, sv * 5.2, 2.0, 0.04, g + 2.96, g + 3.04, DESKI_FRAME, M_STONE)
			_lbox(su * 6.0, sv * 5.2, 0.04, 0.04, g, g + 3.0, DESKI_FRAME, M_STONE)
	for sv: float in [-1.0, 1.0]:
		for k in 5:
			_lbox(-4.0 + k * 2.0, sv * 5.2, 0.035, 0.035, g, g + 3.0, DESKI_FRAME, M_STONE)
		_lbox(0.0, sv * 5.2, 6.0, 0.05, g, g + 0.1, DESKI_FRAME, M_STONE)
		for y: float in [1.0, 2.0, 3.0]:
			_lbox(0.0, sv * 5.2, 6.0, 0.02, g + y - 0.02, g + y + 0.02, mesh, M_STONE)
		if sv > 0.0:
			# the door's white padded frame on the spectator side, by the net (F's photo)
			for du: float in [-0.75, 0.75]:
				_lbox(du, 5.2, 0.06, 0.06, g, g + 2.2, DESKI_LINE, M_STONE)
	# The players: padel court 0 has four, court 1 two.
	var spots := [Vector2(-6.0, -2.4), Vector2(-5.5, 2.5), Vector2(6.0, -2.4), Vector2(5.5, 2.5)]
	for k in (4 if idx == 0 else 2):
		var sp: Vector2 = spots[k] if idx == 0 else spots[k * 2]
		_deski_player(sp, 0.0 if sp.x < 0.0 else PI, g + 0.06, idx * 4 + k, true)


## A player standing at local (u, v) facing the net (yaw 0: towards +u), racket arm out. 1.75 m,
## about 50 triangles. `padel`: a short racket, otherwise a longer one.
func _deski_player(at: Vector2, yaw: float, y: float, seed_n: int, padel: bool) -> void:
	var fwd := _a * cos(yaw) + _b * sin(yaw)
	var side := Vector2(-fwd.y, fwd.x)
	var pos := _w(at.x, at.y)
	var shirt: Color = DESKI_SHIRTS[seed_n % DESKI_SHIRTS.size()]
	var shorts := Color("#232a3a")
	for sd: float in [-1.0, 1.0]:
		var foot := pos + side * 0.14 * sd + fwd * 0.1 * sd
		_beam(Vector3(pos.x + side.x * 0.1 * sd, y + 0.95, pos.y + side.y * 0.1 * sd), Vector3(foot.x, y + 0.04, foot.y), 0.15, shorts)
	var torso_c := pos + fwd * 0.05
	_beam(Vector3(torso_c.x, y + 0.95, torso_c.y), Vector3(torso_c.x, y + 1.5, torso_c.y), 0.34, shirt)
	_beam(Vector3(pos.x, y + 1.52, pos.y), Vector3(pos.x, y + 1.75, pos.y), 0.2, DESKI_SKIN)
	# Arms: the left down, the right out front holding the racket.
	var hand := pos + fwd * 0.55 + side * 0.25
	_beam(Vector3(pos.x + side.x * 0.2, y + 1.45, pos.y + side.y * 0.2), Vector3(hand.x, y + 1.15, hand.y), 0.1, DESKI_SKIN)
	var lh := pos - side * 0.3
	_beam(Vector3(pos.x - side.x * 0.2, y + 1.45, pos.y - side.y * 0.2), Vector3(lh.x, y + 0.9, lh.y), 0.1, DESKI_SKIN)
	var tip := hand + fwd * (0.3 if padel else 0.5)
	_beam(Vector3(hand.x, y + 1.15, hand.y), Vector3(tip.x, y + 1.3, tip.y), 0.35 if padel else 0.28, Color("#e8483c") if padel else Color("#2b2f36"))


# --- Stadion Leguminy (Legia's ground, Łazienkowska) -----------------------------------------

## Stadion Wojska Polskiego on ul. Łazienkowska, home of the capital's football legion (rebuilt
## 2008-2010, about 31,000 seats), under the parody name "Stadion Leguminy" (spec
## docs/landmarks/specs/legia.md). First built 2026-11-01 with no photos, reworked 2026-11-15 from
## Mapillary street photos, rebuilt 2026-11-28 shape first from 3D Tiles (Cesium ion: eight orbits,
## four faces and the top, refs/legia/3dtiles/, never shipped). What the 3D views showed and the
## model now has: the roof is a full rectangle (about 160 x 200 m), not the mapped octagon, made
## of white folded plates about 20 m wide whose outer edge zigzags in plan and height (ridges 27 m
## out at the edge, valleys 23.4 m set 4 m in), diagonal ridges to its four corners, and a dark
## grey polycarbonate band about 10 m wide round a hole of about 80 x 124 m over the pitch; under
## it a dark upper band, a white fascia at 18 m, the open concourse behind slim columns, and all of
## it on a podium deck 7.5 m over Łazienkowska (the north front's row of shops); on the west the
## kept pre-war main stand front, three storeys of tall windows in light grey. Heights are over
## the pitch, which lies at street level. Inside, a lower and an upper tier of green seats round a
## striped 105 x 68 m pitch, floodlights under the hole's rim, LEGUMINA in neon on the north and
## east.
const LEGIA_AT := Vector2(1139.0, 1500.0)
const LEGIA_GREEN := Color("#2b6e3f")
const LEGIA_CONCRETE := Color("#c9cccb")
const LEGIA_RECESS := Color("#2c3136")
const LEGIA_UPPER := Color("#3c454e")      # the upper band under the eave (dark glass and cladding)
const LEGIA_UPPER_N := Color("#5a3a34")    # its dark red cladding on the north (Łazienkowska) side
const LEGIA_WHITE := Color("#eef0ec")
const LEGIA_POLY := Color("#6d7880")       # the polycarbonate band round the hole
const LEGIA_POLY_RIB := Color("#9aa4aa")
const LEGIA_STAND := Color("#d8d9d5")      # the pre-war main stand's front
# Heights over the pitch (street level), from the 3D Tiles face views.
const LEGIA_PODIUM := 7.5
const LEGIA_FASCIA := 18.0
const LEGIA_VALLEY := 23.4
const LEGIA_RIDGE := 27.0
const LEGIA_INNER := 27.5
const LEGIA_HOLE := 26.6
const LEGIA_FOLD := 23.0
# Plan half sizes in the bowl's frame (u across, east; v along the pitch, south), from the top view
# and the mapped outlines: the roof's outer rectangle, the plates' inner fold line, the hole, the
# facade (the mapped 27 m octagon) and its cut corners, the podium deck (the mapped 5.4 m outline).
const LEGIA_ROOF := Vector2(80.0, 100.0)
const LEGIA_SAW := 4.6
const LEGIA_FOLDLINE := Vector2(50.0, 72.0)
const LEGIA_OPEN := Vector2(40.0, 62.0)
const LEGIA_WALL := Vector2(76.0, 96.4)
const LEGIA_CUT := 21.0


func _find_legia() -> void:
	var outline := _tallest_at(LEGIA_AT)
	if outline.size() < 8:
		return
	var box := _box_of([outline])
	# The mapped bowl is about 165 x 205 m and 27 m high; anything else is another building.
	if box.size.x < 140.0 or box.size.x > 200.0 or box.size.y < 170.0 or box.size.y > 240.0:
		return
	var ring := _simplify(outline, 0.6)
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	var c0 := _centre(ring)
	# The pitch's long axis: the outline's principal axis (south-pointing).
	var sxx := 0.0
	var sxy := 0.0
	var syy := 0.0
	for v in ring:
		var d := v - c0
		sxx += d.x * d.x
		sxy += d.x * d.y
		syy += d.y * d.y
	var axis := Vector2.from_angle(0.5 * atan2(2.0 * sxy, sxx - syy))
	if axis.y < 0.0:
		axis = -axis
	var across := Vector2(axis.y, -axis.x)
	# The middle: halfway between the outline's extremes in that frame.
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for v in ring:
		var q := Vector2((v - c0).dot(across), (v - c0).dot(axis))
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	var mid := (lo + hi) * 0.5
	var c := c0 + across * mid.x + axis * mid.y
	# The zone: the bowl and the podium deck round it (the mapped 5.4 m outline and the 20 m west
	# stand fall inside it and are drawn by this model).
	_o = c
	_a = across
	_b = axis
	var deck := _lpoly([[-84.0, -106.0], [91.5, -106.0], [91.5, 105.0], [-84.0, 105.0]])
	_add_site("legia", [outline, deck])
	if sites.is_empty() or sites[-1]["key"] != "legia":
		return
	sites[-1]["centre"] = c
	sites[-1]["axis"] = axis


## A chamfered rectangle in the bowl's frame: half sizes h, corners cut by `cut`, eight corners
## always (so rings of the bowl join quad by quad), counter-clockwise from the north-west.
func _legia_ring(h: Vector2, cut: float) -> PackedVector2Array:
	var k := minf(cut, minf(h.x, h.y) - 0.5)
	return kit_ccw(_lpoly([[-h.x + k, -h.y], [h.x - k, -h.y], [h.x, -h.y + k], [h.x, h.y - k],
			[h.x - k, h.y], [-h.x + k, h.y], [-h.x, h.y - k], [-h.x, -h.y + k]]))


## Puts the bowl's frame back (u across, v along the pitch) after a `kit_front` moved it.
func _legia_frame(c: Vector2, axis: Vector2) -> void:
	_o = c
	_b = axis
	_a = Vector2(axis.y, -axis.x)


func _build_legia(site: Dictionary) -> void:
	var c: Vector2 = site["centre"]
	var axis: Vector2 = site["axis"]
	var across := Vector2(axis.y, -axis.x)
	_o = c
	_a = across
	_b = axis
	var g: float = map.terrain_height(c.x, c.y)
	_g = g
	var none := Color(0, 0, 0, 0)
	var wall: PackedVector2Array = _legia_ring(LEGIA_WALL, LEGIA_CUT)
	var deck := kit_ccw(_lpoly([[-84.0, -106.0], [91.5, -106.0], [91.5, 105.0], [-84.0, 105.0]]))
	var p := g + LEGIA_PODIUM
	# The podium deck: concrete walls from the street, the paved deck round the bowl on top.
	_mode = M_STONE
	_prism(deck, g - 1.0, p, LEGIA_CONCRETE, none, M_STONE)
	_cap_holes(deck, [wall], p, Color("#b6b4ac"))
	_collide(deck)
	_collide(wall)
	# The north front on Łazienkowska: a row of shop and office bays under the deck's edge.
	kit_front(_w(91.5, -106.0), _w(-84.0, -106.0))
	kit_face(0.0)
	for u in kit_rhythm(3.0, 172.5, [1, 1, 1, 1, 1, 1, 1, -0.6, 1, 1, 1, 1, 1, 1, 1]):
		# Shop glass lit from inside at night (M_PAVILION), a concrete lintel over it.
		_kquad(u - 4.6, u + 4.6, g + 0.3, g + 4.0, 0.05, Color("#2b3237"), M_PAVILION)
		_kquad(u - 4.75, u + 4.75, g + 4.0, g + 4.25, 0.08, LEGIA_CONCRETE.darkened(0.15))
	kit_shade(0.5, 175.0, p, 0.9, LEGIA_CONCRETE)
	_legia_frame(c, axis)
	_build_legia_main_stand(g)
	_legia_frame(c, axis)
	# The bowl's wall from the deck to the fascia: the concourse recess 3 m in on the long and
	# short fronts, grey louvres across the cut corners.
	var recess: PackedVector2Array = _legia_ring(LEGIA_WALL - Vector2(3.0, 3.0), LEGIA_CUT - 1.2)
	var n := wall.size()
	for i in n:
		var i1 := (i + 1) % n
		var out := _out(wall, wall[i], wall[i1])
		if i % 2 == 1:  # the cut corners (the ring alternates long edge, corner)
			_mode = M_STONE
			_wall(wall[i], wall[i1], p, g + LEGIA_FASCIA, out, Color("#474e55"))
			for k in 7:  # grey louvres over the dark wall
				var y := p + 0.7 + k * 1.35
				_wall(wall[i] + out * 0.08, wall[i1] + out * 0.08, y, y + 0.75, out, Color("#8d959b"))
			continue
		_mode = M_STONE
		_wall(recess[i], recess[i1], p, g + LEGIA_FASCIA, out, LEGIA_RECESS)
		# The concourse's lights: a lit strip along the recess under the fascia, on at night.
		_mode = M_LAMP
		_wall(recess[i] + out * 0.05, recess[i1] + out * 0.05, g + LEGIA_FASCIA - 2.0, g + LEGIA_FASCIA - 1.6, out,
				Color("#fff1c9"))
	# The white fascia: a band 1 m deep round the upper wall's rectangle, its soffit closing the
	# corners over the cut glass.
	var upper: PackedVector2Array = _legia_ring(LEGIA_ROOF - Vector2(LEGIA_SAW, LEGIA_SAW), 0.0)
	_mode = M_STONE
	_prism(upper, g + LEGIA_FASCIA - 1.1, g + LEGIA_FASCIA, Color("#f6f7f4"), none, M_STONE)
	_cap_holes(upper, [recess], g + LEGIA_FASCIA - 1.1, LEGIA_WHITE.darkened(0.25))
	# Columns and banners on the long and short fronts, one column under each roof valley.
	_build_legia_concourse(wall, recess, p, g)
	# The roof: folded plates on each side, its own upper wall under the zigzag eave, the
	# polycarbonate band and the rim round the hole.
	_build_legia_roof(g)
	# The bowl inside: boards, the lower tier, a gangway, the boxes, the upper tier up under the
	# roof. Seats green all round (the 3D views), the corners a shade darker.
	var rings := [
		[_legia_ring(Vector2(38.0, 55.5), 3.0), g + 0.4, Color("#2d3138"), 0],
		[_legia_ring(Vector2(38.0, 55.5), 3.0), g + 1.2, none, 1],
		[_legia_ring(Vector2(54.0, 71.0), 12.0), g + 9.5, Color("#8e8a88"), 0],
		[_legia_ring(Vector2(57.0, 74.0), 13.0), g + 9.5, Color("#3d4652"), 0],
		[_legia_ring(Vector2(57.0, 74.0), 13.0), g + 12.5, none, 2],
		[_legia_ring(LEGIA_WALL - Vector2(3.2, 3.2), LEGIA_CUT - 1.3), g + 22.0, none, 0]]
	var seat_lo := [Color("#2f7d4a"), Color("#28703f")]
	var seat_hi := [Color("#2a7343"), Color("#2f7d4a")]
	_mode = M_STONE
	for t in range(1, rings.size()):
		var r0: PackedVector2Array = rings[t - 1][0]
		var y0: float = rings[t - 1][1]
		var col: Color = rings[t - 1][2]
		var seats: int = rings[t - 1][3]
		var r1: PackedVector2Array = rings[t][0]
		var y1: float = rings[t][1]
		for k in r0.size():
			var k1 := (k + 1) % r0.size()
			var q0 := Vector3(r0[k].x, y0, r0[k].y)
			var q1 := Vector3(r0[k1].x, y0, r0[k1].y)
			var q2 := Vector3(r1[k1].x, y1, r1[k1].y)
			var q3 := Vector3(r1[k].x, y1, r1[k].y)
			var nr := (q1 - q0).cross(q3 - q0).normalized()
			if absf(nr.y) < 0.2:
				if Vector2(nr.x, nr.z).dot((r0[k] + r0[k1]) * 0.5 - c) > 0.0:
					nr = -nr
			elif nr.y < 0.0:
				nr = -nr
			var tone := col
			if seats == 1:
				tone = seat_lo[k % seat_lo.size()]
			elif seats == 2:
				tone = seat_hi[k % seat_hi.size()]
			_quad(q0, q1, q2, q3, nr, tone)
	# The ground under the pitch: the grass, its lines and the seats lie over it (legia_bowl.gd, which
	# keeps them green in winter).
	_cap(rings[0][0], g + 0.3, Color("#4f8a3a"))
	# LEGUMINA in neon on the upper band of the north (street) and east fronts, low enough to stand clear of
	# the folds' valleys over it.
	var word := "LEGUMINA"
	for s: Array in [[Vector2(0.0, -(LEGIA_ROOF.y - LEGIA_SAW) - 0.6), -axis], [Vector2(LEGIA_ROOF.x - LEGIA_SAW + 0.6, 0.0), across]]:
		var q: Vector2 = s[0]
		var f: Vector2 = s[1]
		var at_w := _w(q.x, q.y)
		signs.append([word, Vector3(at_w.x, g + 19.9, at_w.y), Vector3(f.x, 0.0, f.y),
				22.0 / Neon.length_of(word), Color(0.35, 1.0, 0.55)])


## The pre-war main stand's front on the west (the mapped 20 m outline): three storeys of light
## grey wall over a darker base, tall windows on the two lower floors and small square ones in
## the attic storey, in three wings (the face view from the west), a flat top and a set-back
## parapet. The lean kit's casements in white frames, its shade under the cornice.
func _build_legia_main_stand(g: float) -> void:
	var u0 := -LEGIA_WALL.x
	var u1 := -84.0
	var v0 := -64.0
	var v1 := 50.0
	_lbox((u0 + u1) * 0.5, (v0 + v1) * 0.5, (u0 - u1) * 0.5, (v1 - v0) * 0.5, g - 1.0, g + 14.5, LEGIA_STAND, M_STONE,
			Color("#9fa3a4"))
	# Its roof: one long grey sheet leaning on the bowl, ribbed every 1.9 m, with a gutter along the front.
	var lean := func(u: float, v: float, lift: float) -> Vector3:
		var q := _w(u, v)
		return Vector3(q.x, g + lerpf(14.9, 21.0, (u - u1) / (u0 - u1)) + lift, q.y)
	var up := Vector3(-_a.x * 0.6, 0.8, -_a.y * 0.6)
	_quad(lean.call(u1, v0, 0.0), lean.call(u0, v0, 0.0), lean.call(u0, v1, 0.0), lean.call(u1, v1, 0.0), up, Color("#7f878c"))
	for v: float in [v0, v1]:
		var foot := _w(u0, v)
		var toe := _w(u1, v)
		var n := Vector3(_b.x, 0.0, _b.y) * (-1.0 if v == v0 else 1.0)
		_tri(Vector3(toe.x, g + 14.5, toe.y), Vector3(foot.x, g + 14.5, foot.y), lean.call(u0, v, 0.0), n, LEGIA_STAND,
				Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for k in 59:
		var v := v0 + 1.5 + 1.9 * k
		_quad(lean.call(u1, v - 0.22, 0.07), lean.call(u0, v - 0.22, 0.07), lean.call(u0, v + 0.22, 0.07),
				lean.call(u1, v + 0.22, 0.07), up, Color("#a9b0b3"))
	_lbox(u1 + 0.1, (v0 + v1) * 0.5, 0.25, (v1 - v0) * 0.5 + 0.1, g + 14.5, g + 15.0, Color("#d5d8d6"), M_STONE)
	# The west face, u running north to south.
	var width := kit_front(_w(u1, v0), _w(u1, v1))
	kit_face(0.0)
	_kquad(0.0, width, g - 0.5, g + 1.8, 0.03, Color("#c3aea8"))
	var cols := kit_rhythm(3.0, width - 3.0, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -2,
			1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var frame := Color("#f1f1ee")
	kit_casements(cols, [g + 2.3, g + 6.2], 2.6, 0.62, frame, PAL_GLASS_DARK, Bars.NONE, false)
	kit_panes(cols, [g + 11.2], 0.9, 0.9, PAL_GLASS_DARK)
	kit_shade(0.0, width, g + 14.5, 0.6, LEGIA_STAND)


## The concourse columns (slim, white, one under each roof valley on the long and short fronts)
## and the banners hung between them on every third bay, green and white in turn.
func _build_legia_concourse(wall: PackedVector2Array, recess: PackedVector2Array, p: float, g: float) -> void:
	_mode = M_STONE
	var bay_no := 0
	for i in range(0, wall.size(), 2):
		var a := wall[i]
		var b := wall[(i + 1) % wall.size()]
		var out := _out(wall, a, b)
		var along := (b - a).normalized()
		var bays := maxi(int(round(a.distance_to(b) / LEGIA_FOLD)), 1)
		for j in range(1, bays):
			var q := a.lerp(b, float(j) / bays)
			var s0 := q - along * 0.45
			var s1 := q + along * 0.45
			_wall(s0, s1, p, g + LEGIA_FASCIA - 1.1, out, Color("#e2e4e2"))
			_wall(s0 - out * 0.9, s0, p, g + LEGIA_FASCIA - 1.1, -along, Color("#b9bcbc"))
		for j in bays:
			bay_no += 1
			if bay_no % 3 != 1:
				continue
			var q0 := a.lerp(b, float(j) / bays) + along * 1.2 - out * 0.4
			var q1 := a.lerp(b, float(j + 1) / bays) - along * 1.2 - out * 0.4
			_wall(q0, q1, p + 2.5, p + 9.0, out, LEGIA_GREEN if bay_no % 2 == 1 else LEGIA_WHITE)
	# The concrete stair blocks at deck level between the columns (the east and south fronts).
	for i in range(0, recess.size(), 2):
		var a := recess[i]
		var b := recess[(i + 1) % recess.size()]
		var out := _out(recess, a, b)
		if out.dot(_a) < 0.9 and out.dot(_b) < 0.9:
			continue  # only the east and south fronts have them
		var along := (b - a).normalized()
		var bays := maxi(int(round(a.distance_to(b) / LEGIA_FOLD)), 1)
		for j in bays:
			var m := a.lerp(b, (float(j) + 0.5) / bays)
			var r := PackedVector2Array([m - along * 4.0, m + along * 4.0, m + along * 4.0 + out * 3.6, m - along * 4.0 + out * 3.6])
			_prism(kit_ccw(r), p, p + 3.4, Color("#7b7570"), Color("#6b6661"), M_STONE)


## The roof: on each side folded plates from the inner fold line (LEGIA_FOLDLINE) out to a
## zigzag eave on the outer rectangle (LEGIA_ROOF): ridges at the rectangle at LEGIA_RIDGE,
## valleys LEGIA_SAW in at LEGIA_VALLEY, each corner's diagonal a ridge; under the eave the upper
## wall from the fascia up to the plates (dark glass and cladding, dark red on the north); the
## polycarbonate band down to the hole, a dark rim round it and the floodlight strip under it.
func _build_legia_roof(g: float) -> void:
	var outer: PackedVector2Array = _legia_ring(LEGIA_ROOF, 0.0)
	var inner: PackedVector2Array = _legia_ring(LEGIA_FOLDLINE, 0.0)
	var hole: PackedVector2Array = _legia_ring(LEGIA_OPEN, 0.0)
	# _legia_ring with no cut repeats each corner: keep corners 0, 2, 4, 6 of the eight.
	var oc := [outer[0], outer[2], outer[4], outer[6]]
	var ic := [inner[0], inner[2], inner[4], inner[6]]
	var hc := [hole[0], hole[2], hole[4], hole[6]]
	var ctr := _w(0.0, 0.0)
	var fascia := g + LEGIA_FASCIA
	for s in 4:
		var s1 := (s + 1) % 4
		var o0: Vector2 = oc[s]
		var o1: Vector2 = oc[s1]
		var i0: Vector2 = ic[s]
		var i1: Vector2 = ic[s1]
		var mid := (o0 + o1) * 0.5
		var inward := (ctr - mid).normalized()
		inward = (inward - (o1 - o0).normalized() * inward.dot((o1 - o0).normalized())).normalized()
		var north := inward.dot(_b) > 0.9  # the north side: its inward direction points south
		var m := maxi(int(round(o0.distance_to(o1) / LEGIA_FOLD)), 1)
		var pts_o: Array[Vector3] = []
		var pts_i: Array[Vector3] = []
		var pts_w: Array[Vector3] = []  # the upper wall's top, on the line of the valleys
		for j in 2 * m + 1:
			var t := float(j) / (2 * m)
			var oo := o0.lerp(o1, t)
			var ii := i0.lerp(i1, t)
			var ridge := j % 2 == 0
			var oy := g + (LEGIA_RIDGE + (0.6 if j == 0 or j == 2 * m else 0.0) if ridge else LEGIA_VALLEY)
			if not ridge:
				oo += inward * LEGIA_SAW
			pts_o.append(Vector3(oo.x, oy, oo.y))
			pts_i.append(Vector3(ii.x, g + LEGIA_INNER, ii.y))
			# Where this fold line crosses the valleys' line (LEGIA_SAW in from the rectangle).
			var depth := (oo - ii).dot(-inward)
			var f := 0.0 if not ridge else clampf(LEGIA_SAW / maxf(depth, 0.1), 0.0, 1.0)
			pts_w.append(Vector3(oo.x, oy, oo.y).lerp(Vector3(ii.x, g + LEGIA_INNER, ii.y), f))
		for j in 2 * m:
			var a := pts_o[j]
			var b := pts_o[j + 1]
			var bi := pts_i[j + 1]
			var ai := pts_i[j]
			_mode = M_MEMBRANE
			var tone := Color("#f6f6f3") if j % 2 == 0 else Color("#e8eae7")
			for tri: Array in [[a, b, bi], [a, bi, ai]]:
				var q0: Vector3 = tri[0]
				var q1: Vector3 = tri[1]
				var q2: Vector3 = tri[2]
				var nr := (q1 - q0).cross(q2 - q0).normalized()
				if nr.y < 0.0:
					nr = -nr
				_tri(q0, q1, q2, nr, tone, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
			# The upper wall under this half fold, from the fascia to the plate.
			var wa := pts_w[j]
			var wb := pts_w[j + 1]
			_mode = M_STONE
			_quad(Vector3(wa.x, fascia, wa.z), Vector3(wb.x, fascia, wb.z), wb, wa,
					Vector3(-inward.x, 0.0, -inward.y), LEGIA_UPPER_N if north else LEGIA_UPPER)
		# The polycarbonate band from the fold line down to the hole, and the rim.
		var h0: Vector2 = hc[s]
		var h1: Vector2 = hc[s1]
		_mode = M_STONE
		_quad(Vector3(i0.x, g + LEGIA_INNER, i0.y), Vector3(i1.x, g + LEGIA_INNER, i1.y),
				Vector3(h1.x, g + LEGIA_HOLE, h1.y), Vector3(h0.x, g + LEGIA_HOLE, h0.y), Vector3.UP, LEGIA_POLY)
		# its steel: ribs across every 2.6 m or so, and two purlins along
		var ribs := maxi(roundi(h0.distance_to(h1) / 2.6), 1)
		for j in ribs:  # the last one is the next side's first
			var hp := h0.lerp(h1, float(j) / ribs)
			var ip := i0.lerp(i1, float(j) / ribs)
			var e := (h1 - h0).normalized() * 0.22
			_quad(Vector3(ip.x - e.x, g + LEGIA_INNER + 0.08, ip.y - e.y), Vector3(ip.x + e.x, g + LEGIA_INNER + 0.08, ip.y + e.y),
					Vector3(hp.x + e.x, g + LEGIA_HOLE + 0.08, hp.y + e.y), Vector3(hp.x - e.x, g + LEGIA_HOLE + 0.08, hp.y - e.y),
					Vector3.UP, LEGIA_POLY_RIB)
		for share: float in [0.3, 0.68]:
			var y := g + lerpf(LEGIA_INNER, LEGIA_HOLE, share) + 0.14
			var pa := i0.lerp(h0, share).move_toward(i1.lerp(h1, share), 0.3)  # clear of the next side's at the corner
			var pb := i1.lerp(h1, share).move_toward(i0.lerp(h0, share), 0.3)
			var e := inward * 0.25
			_quad(Vector3(pa.x - e.x, y, pa.y - e.y), Vector3(pb.x - e.x, y, pb.y - e.y), Vector3(pb.x + e.x, y, pb.y + e.y),
					Vector3(pa.x + e.x, y, pa.y + e.y), Vector3.UP, LEGIA_POLY_RIB)
		_quad(Vector3(h0.x, g + LEGIA_HOLE - 1.3, h0.y), Vector3(h1.x, g + LEGIA_HOLE - 1.3, h1.y),
				Vector3(h1.x, g + LEGIA_HOLE + 0.3, h1.y), Vector3(h0.x, g + LEGIA_HOLE + 0.3, h0.y),
				Vector3(inward.x, 0.0, inward.y), Color("#3b4046"))
		_mode = M_LAMP
		var l0 := h0 + inward * 0.2
		var l1 := h1 + inward * 0.2
		_quad(Vector3(l0.x, g + LEGIA_HOLE - 2.0, l0.y), Vector3(l1.x, g + LEGIA_HOLE - 2.0, l1.y),
				Vector3(l1.x, g + LEGIA_HOLE - 1.4, l1.y), Vector3(l0.x, g + LEGIA_HOLE - 1.4, l0.y),
				Vector3(inward.x, 0.0, inward.y), Color("#fff1c9"))
	_mode = M_STONE


# --- Zamek Ujazdowski ---------------------------------------------------------------------------

## Ujazdowski Castle (F, 2026-11-01: "improve Ujazdów and the castle on it"). Baroque, built for
## Sigismund III in 1619-24, razed in 1944, rebuilt from 1975 as the Centre for Contemporary Art.
## Four steep-roofed wings round a square courtyard, a round tower with a copper cap at each
## outer corner, a forward portal in the west wing and a wide projecting bay in the east one,
## over the escarpment. OSM maps the outline (towers as bumps), the eaves (8.8 m), the ridges
## (15 m) and the copper roofs; the courtyard, the portal and the tower caps are our estimates
## (no photo from the cloud). Frame: u along the north wall (2.25 degrees off east), +v south.
## Spec docs/landmarks/specs/ujazdowski.md.
const UJ_O := Vector2(460.5, 1601.7)
const UJ_ANGLE := 0.03927
const UJ_WALL := Color("#ece4d0")
const UJ_STONE := Color("#bdb4a0")
const UJ_TRIM := Color("#f5efe0")
const UJ_COPPER := Color("#8fae9b")
const UJ_EAVE := 9.0
const UJ_TOWERS := [Vector2(-28.2, -26.5), Vector2(24.0, -26.5), Vector2(24.0, 26.5), Vector2(-28.2, 26.5)]
## The four wings: u centre, v centre, half u, half v (west, east, north, south).
const UJ_WINGS := [Vector4(-22.4, 0.25, 5.0, 25.75), Vector4(18.6, 0.25, 5.0, 25.75),
		Vector4(-1.9, -20.75, 15.5, 4.75), Vector4(-1.9, 21.25, 15.5, 4.75)]


func _find_ujazdowski() -> void:
	var ring := _landmark("Zamek Ujazdowski")
	if ring.size() >= 3:
		_add_site("ujazdowski", [ring])


func _build_ujazdowski(site: Dictionary) -> void:
	var ring: PackedVector2Array = (site["zone"] as Array)[0]
	var none := Color(0, 0, 0, 0)
	_o = UJ_O
	_a = Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(ring)
	var g := _g
	var copper_dark := UJ_COPPER.darkened(0.12)
	for wi in UJ_WINGS.size():
		var w: Vector4 = UJ_WINGS[wi]
		var e := UJ_EAVE + 0.01 * wi  # a hair apart, so the wings' coplanar eaves don't z-fight
		_lbox(w.x, w.y, w.z, w.w, g - 0.6, g + e - 0.4, UJ_WALL, M_MONUMENT, none)
		_lbox(w.x, w.y, w.z + 0.25, w.w + 0.25, g - 0.6, g + 1.1, UJ_STONE, M_STONE)  # the plinth
		_lbox(w.x, w.y, w.z + 0.4, w.w + 0.4, g + e - 0.8, g + e, UJ_TRIM, M_STONE)  # the cornice
		_mode = M_STONE
		_hip(w.x, w.y, w.z + 0.7, w.w + 0.7, g + e, 6.2, UJ_COPPER)
	# The east wing's wide bay and its lower roof.
	_lbox(26.45, 0.25, 2.85, 12.25, g - 0.6, g + UJ_EAVE, UJ_WALL, M_MONUMENT, none)
	_lbox(26.45, 0.25, 3.1, 12.5, g - 0.6, g + 1.1, UJ_STONE, M_STONE)
	_lbox(26.45, 0.25, 3.25, 12.65, g + UJ_EAVE - 0.8, g + UJ_EAVE, UJ_TRIM, M_STONE)
	_mode = M_STONE
	_hip(26.45, 0.25, 3.55, 13.0, g + UJ_EAVE, 3.4, UJ_COPPER)
	# The round towers: plinth, shaft, cornice, then a flared bell, a lantern and a spire.
	for t: Vector2 in UJ_TOWERS:
		var c := _w(t.x, t.y)
		_mode = M_STONE
		_prism(_circle(c, 3.65, 8), g - 0.6, g + 1.3, UJ_STONE, none, M_STONE)
		_prism(_circle(c, 3.35, 8), g - 0.6, g + 16.0, UJ_WALL, none, M_MONUMENT)
		_prism(_circle(c, 3.8, 8), g + 15.1, g + 16.0, UJ_TRIM, UJ_TRIM.darkened(0.06), M_STONE, M_STONE)
		_mode = M_STONE
		_frustum(_circle(c, 3.9, 8), g + 16.0, _circle(c, 4.1, 8), g + 17.0, UJ_COPPER)
		_frustum(_circle(c, 4.1, 8), g + 17.0, _circle(c, 2.3, 8), g + 19.8, UJ_COPPER)
		_frustum(_circle(c, 2.3, 8), g + 19.8, _circle(c, 1.3, 8), g + 21.6, copper_dark)
		_prism(_circle(c, 1.0, 8), g + 21.6, g + 23.0, UJ_TRIM, none, M_STONE)
		_pyramid(_circle(c, 1.25, 8), g + 23.0, g + 26.5, copper_dark)
	_portal(g)
	_dormers(g)
	_o = UJ_O  # the portal and the dormers turned the frame: back to the castle's own
	_a = Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	for ch: Vector2 in [Vector2(-22.4, -12.0), Vector2(-22.4, 13.0), Vector2(18.6, -14.0), Vector2(18.6, 14.0),
			Vector2(-8.0, -20.75), Vector2(6.0, 21.25)]:  # six chimneys on the ridges
		_lbox(ch.x, ch.y, 0.45, 0.45, g + 13.2, g + 16.8, UJ_STONE.darkened(0.15), M_STONE, UJ_STONE.darkened(0.3))
	_collide(ring)


## The west portal: three steps, a bay standing 1.2 m out, a lit door between trimmed posts and a
## pediment over the eave, in a frame turned to face out of the wall.
func _portal(g: float) -> void:
	_b = -Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))  # out of the west wall
	_a = Vector2(-_b.y, _b.x)
	_o = _w_main(-27.4, 0.25)
	_mode = M_STONE
	for k in 3:
		var d := 0.9 * (3 - k)
		_lbox(0.0, 1.2 + d * 0.5, 3.4, d * 0.5, g - 0.4, g + 0.2 * (k + 1), UJ_STONE.lightened(0.04), M_STONE)
	_lbox(0.0, 0.6, 4.0, 0.6, g - 0.6, g + UJ_EAVE + 1.4, UJ_WALL, M_MONUMENT, UJ_TRIM)
	_mode = M_PAVILION
	_wall(_w(-1.1, 1.23), _w(1.1, 1.23), g + 0.8, g + 4.6, _b, Color("#f3d9a8"))
	_mode = M_STONE
	for sd: float in [-1.0, 1.0]:
		_lbox(sd * 1.5, 1.25, 0.3, 0.08, g + 0.6, g + 5.2, UJ_TRIM, M_STONE)
		_mode = M_LAMP
		_lbox(sd * 2.8, 1.3, 0.1, 0.1, g + 2.6, g + 3.0, HOTEL_LAMP, M_LAMP)
		_mode = M_STONE
	_lbox(0.0, 1.25, 1.9, 0.08, g + 4.6, g + 5.2, UJ_TRIM, M_STONE)
	_a = _b  # the pediment's frame: u out of the wall, v across
	_b = Vector2(-_a.y, _a.x)
	_lbox(0.4, 0.0, 0.8, 4.3, g + UJ_EAVE + 1.4, g + UJ_EAVE + 2.0, UJ_TRIM, M_STONE)
	_gable(1.2, -0.4, 0.0, 4.3, g + UJ_EAVE + 2.0, 2.2, UJ_TRIM, UJ_COPPER)


## A point in the castle's own frame (the portal turns the working frame, so this one doesn't).
func _w_main(u: float, v: float) -> Vector2:
	var a := Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))
	return UJ_O + a * u + Vector2(-a.y, a.x) * v


## Hipped dormers on the four outer roof faces, one every 6 m, clear of the portal.
func _dormers(g: float) -> void:
	var a0 := Vector2(cos(UJ_ANGLE), sin(UJ_ANGLE))
	var b0 := Vector2(-a0.y, a0.x)
	# [start, end] of each face and its outward normal, in the castle frame.
	var faces := [
		[Vector2(-27.4, -22.0), Vector2(-27.4, 22.0), -a0],  # west
		[Vector2(-22.0, -25.5), Vector2(19.0, -25.5), -b0],  # north
		[Vector2(-22.0, 26.0), Vector2(19.0, 26.0), b0],     # south
		[Vector2(23.6, -24.0), Vector2(23.6, -13.5), a0],    # east, north of the bay
		[Vector2(23.6, 14.0), Vector2(23.6, 24.0), a0],      # east, south of the bay
	]
	for f in faces:
		var p0 := _w_main((f[0] as Vector2).x, (f[0] as Vector2).y)
		var p1 := _w_main((f[1] as Vector2).x, (f[1] as Vector2).y)
		var out: Vector2 = f[2]
		var flen := p0.distance_to(p1)
		var cnt := floori(flen / 6.0) + 1
		_o = p0
		_b = out
		_a = (p1 - p0) / flen
		for j in cnt:
			var u := flen * (j + 0.5) / cnt
			if f[0] == Vector2(-27.4, -22.0) and absf(u - flen * 0.5) < 5.5:
				continue  # the portal's pediment
			var y := g + UJ_EAVE + 2.2
			_mode = M_STONE
			_lbox(u, -2.2, 0.55, 0.6, y, y + 2.1, UJ_WALL, M_STONE, UJ_WALL)
			_hip(u, -2.2, 0.7, 0.75, y + 2.1, 0.8, UJ_COPPER.lightened(0.05))
			_mode = M_GLASS
			_wall(_w(u - 0.32, -1.59), _w(u + 0.32, -1.59), y + 0.4, y + 1.7, out, Color("#353a40"))
const SOBIESKI_H := 31.0
## The postmodern bands of the hotel on Plac Zawiszy: salmon, butter yellow, mint, teal, one magenta stripe.
const SOBIESKI_BANDS := [Color("#e59a86"), Color("#f0d27a"), Color("#8fd0b4"), Color("#2f8f9a")]
const SOBIESKI_MAGENTA := Color("#c2287a")


## Radisson Blu Sobieski (Plac Zawiszy 1) as "Radysław Blu": the OSM outline is a plain extrusion,
## the real hotel is a block in colourful postmodern bands. Built whole from the outline's `ring`:
## three set-back tiers in salmon, yellow and mint under a teal crown, a magenta stripe, coloured
## fins on every public front, and a canopy with the name on the longest one. Spec sobieski.md.
func _build_sobieski(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["ring"]
	var g := _ground_under(ring)
	_g = g
	var none := Color(0, 0, 0, 0)
	var n := ring.size()
	var salmon: Color = SOBIESKI_BANDS[0]
	var yellow: Color = SOBIESKI_BANDS[1]
	var mint: Color = SOBIESKI_BANDS[2]
	var teal: Color = SOBIESKI_BANDS[3]
	var glass := Color("#3a4650")
	_mode = M_STONE
	_prism(_inset_ring(ring, -0.3), g - 0.6, g + 4.6, teal.darkened(0.25), none, M_STONE)  # the plinth
	_bays(ring, 0.9, 4.0, 4.0, 2.2, glass, PackedVector2Array())
	_prism(ring, g + 4.6, g + 13.0, salmon, none, M_MONUMENT)
	_prism(_inset_ring(ring, -0.35), g + 13.0, g + 13.7, _magenta_dark(), none, M_STONE)  # the stripe
	var t2 := _inset_ring(ring, 1.4)
	_prism(t2, g + 13.7, g + 22.0, yellow, none, M_MONUMENT)
	_prism(_inset_ring(t2, -0.3), g + 22.0, g + 22.6, SOBIESKI_MAGENTA, none, M_STONE)
	var t3 := _inset_ring(ring, 2.8)
	_prism(t3, g + 22.6, g + SOBIESKI_H - 2.2, mint, none, M_MONUMENT)
	_prism(_inset_ring(t3, -0.25), g + SOBIESKI_H - 2.2, g + SOBIESKI_H, teal, teal.lightened(0.1), M_STONE, M_STONE)  # the crown
	var avoid_front := -1
	var front_len := 0.0
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var el := a.distance_to(b)
		if el > front_len:
			front_len = el
			avoid_front = i
		if el < 10.0:
			continue
		_o = a
		_b = _out(ring, a, b)
		_a = (b - a) / el
		var cnt := floori((el - 3.0) / 6.0)
		var u0 := (el - (cnt - 1) * 6.0) * 0.5
		for j in cnt:  # coloured fins up the salmon and yellow tiers
			var u := u0 + j * 6.0
			var col: Color = SOBIESKI_BANDS[(j + i) % 4]
			_lbox(u, 0.2, 0.28, 0.3, g + 4.6, g + 13.0, col.darkened(0.08), M_STONE, col)
			_lbox(u, -1.2, 0.28, 0.3, g + 13.7, g + 22.0, col.lightened(0.05), M_STONE, col)
	if avoid_front < 0 or front_len < 16.0:
		_collide(ring)
		return
	var a2 := ring[avoid_front]
	var b2 := ring[(avoid_front + 1) % n]
	var out := _out(ring, a2, b2)
	_o = (a2 + b2) * 0.5
	_b = out
	_a = (b2 - a2) / front_len
	_mode = M_PAVILION
	_wall(_w(-3.2, 0.62), _w(3.2, 0.62), g + 0.05, g + 4.0, out, Color("#f3d9a8"))
	_mode = M_STONE
	_lbox(0.0, 2.2, 4.2, 1.6, g + 4.2, g + 4.5, SOBIESKI_MAGENTA, M_STONE, SOBIESKI_MAGENTA.lightened(0.12))
	for sd: float in [-1.0, 1.0]:
		_column(sd * 3.8, 3.4, 0.14, g - 0.2, g + 4.2, Color("#f2ebd8"))
	_lbox(0.0, 0.55, 5.0, 0.12, g + 4.8, g + 6.4, Color("#1f2a33"), M_STONE, Color("#2a3844"))
	var word := "RADYSŁAW BLU"
	var face := _w(0.0, 0.7)
	signs.append([word, Vector3(face.x, g + 5.05, face.y), Vector3(out.x, 0.0, out.y),
			minf(0.2, 8.6 / Neon.length_of(word)), Color(0.3, 0.85, 1.0)])
	_collide(ring)


func _magenta_dark() -> Color:
	return SOBIESKI_MAGENTA.darkened(0.15)


# Powiśle's boulevards (Bulwary Wiślane, rebuilt 2017-2020) between Most Śląsko-Dąbrowski and
# Tamka: OpenStreetMap maps the six concrete bar pavilions set into Bulwar Grzymały-Siedleckiego
# as 4.3 m boxes, and the boulevard's bar containers and kiosks at Karowa, by the Marina barge
# and by Kaskada as blocks up to 14 m tall. Here the pavilions get glass river fronts, green
# roofs, terraces with umbrellas and bulbs; the containers are corrugated shipping boxes with a
# lit hatch, an awning and deck chairs; timber deck strips with leżaki line the water's edge.
# Parody names only (no real bar's name on a sign or a card).


# --- Dyrekcja Wodociągów (docs/landmarks/specs/mpwik.md) ----------------------------------------

# The pale stone and charcoal deck follow the street photos and existing photo-front palette.
const MPWIK_WALL := Color("#b4b2a8")
const MPWIK_ACCENT := Color("#676b6d")
const MPWIK_FRAME := Color("#e4e4dc")
const MPWIK_GLASS := Color("#566d78")
const MPWIK_LOBBY := Color("#bca888")
const MPWIK_ROOF := Color("#6c6a66")
const MPWIK_SERVICE_ROOF := Color("#747572")
const MPWIK_DECK := 21.25
# Edge numbers follow the simplified survey ring from its north-east corner.
# kit_front_out walks the square from the entrance north, and Nowogrodzka from west to east.
const MPWIK_STREET_BAYS := {
	0: [1, 1.05], 2: [0.9, 1, 1, 1, 1, -0.35],
	5: [1], 7: [1, 1, 1, 1, 1, -0.30], 9: [0.85],
}
const MPWIK_REAR_BAYS := {10: 3, 11: 2, 12: 2, 17: 2, 24: 3}


## The headquarters is north of the Filtry precinct, on the Nowogrodzka corner.
func _build_mpwik(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.3))
	_g = _ground_under(outline)
	_mode = M_STONE
	var deck := _g + MPWIK_DECK
	_prism(ring, _g - 1.1, deck, MPWIK_WALL, MPWIK_ROOF)
	_collide(ring)

	# The west return rises through the main deck. The surveyed step cuts across the return's foot.
	var west_cut := _pts([-2010.0, 937.0, -1972.8, 937.0, -1983.8, 996.0, -2010.0, 996.0])
	var west := kit_ccw(_largest(Geometry2D.intersect_polygons(ring, west_cut)))
	var eave := _g + 23.5
	_prism(west, deck, eave, MPWIK_WALL, Color.TRANSPARENT)
	_frustum(west, eave, _ring_out(west, -0.65), _g + 24.0, MPWIK_ROOF, MPWIK_ROOF)

	# The low saddle and setback stair head sit above the courtyard elbow.
	var saddle := _pts([-1964.2, 962.6, -1961.2, 960.1, -1959.25, 961.65,
		-1952.8, 963.0, -1950.4, 965.6, -1955.9, 972.9, -1959.9, 971.3, -1962.9, 966.2])
	var stair_head := _pts([-1963.5, 962.75, -1961.05, 960.75, -1957.15, 964.3,
		-1959.45, 967.2, -1962.5, 965.3])
	_prism(saddle, deck, _g + 22.65, MPWIK_WALL, MPWIK_SERVICE_ROOF)
	_prism(stair_head, _g + 22.65, _g + 24.9, MPWIK_WALL, MPWIK_SERVICE_ROOF)

	var east_upstand := _pts([-1949.8, 942.0, -1947.1, 941.3, -1949.8, 962.3, -1952.5, 962.0])
	var south_upstand := _pts([-1977.5, 978.5, -1960.1, 971.7, -1959.3, 974.35, -1976.5, 981.0])
	for upstand: PackedVector2Array in [east_upstand, south_upstand]:
		_prism(upstand, deck, _g + 22.25, MPWIK_SERVICE_ROOF, MPWIK_SERVICE_ROOF)

	_mpwik_facades(ring)


func _mpwik_facades(ring: PackedVector2Array) -> void:
	var upper := [_g + 6.85, _g + 10.70, _g + 14.55]
	for i: int in MPWIK_STREET_BAYS:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", MPWIK_DECK)
		var bays := kit_rhythm(0.65, width - 0.65, MPWIK_STREET_BAYS[i])
		kit_casements(bays, upper, 2.30, 0.79, MPWIK_FRAME, MPWIK_GLASS, Bars.CROSS)
		kit_casements(bays, [_g + 2.15], 3.04, 0.79, MPWIK_FRAME, MPWIK_GLASS, Bars.CROSS)
		kit_lesenes(0.05, width - 0.05, _g - 0.25, _g + 1.8, 1, MPWIK_ACCENT, width - 0.10)
		kit_panes(bays, [_g + 0.55], 1.04, 0.62, MPWIK_GLASS.darkened(0.43), 0.085, false)
		# The 9 cm course breaks stay visible at the low graphics scale.
		for course: int in range(1, 8):
			kit_shade(0.04, width - 0.04, _g + 1.84 + course * 0.455, 0.09, MPWIK_WALL.lightened(0.12))
		kit_ledge(0.04, width - 0.04, _g + 5.52, 0.22, MPWIK_WALL, 0.13)
		kit_shade(0.05, width - 0.05, _g + MPWIK_DECK - 0.18, 0.23, MPWIK_WALL)

	for i: int in MPWIK_REAR_BAYS:
		var a := ring[i]
		var b := ring[i + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("office_rows", MPWIK_DECK)
		kit_panes(_spread(0.65, width - 0.65, MPWIK_REAR_BAYS[i]),
				[_g + 2.35, _g + 7.0, _g + 10.85, _g + 14.70], 1.10, 2.0, MPWIK_GLASS)

	var width := kit_front_out(ring[3], ring[4], _out(ring, ring[3], ring[4]))
	_mpwik_entrance(width)


## The entrance retains the chamfer's three bays below one broad upper window.
func _mpwik_entrance(width: float) -> void:
	kit_night("office_rows", MPWIK_DECK)
	var bays := kit_rhythm(0.65, width - 0.65, [1, 1.25, 1])
	var middle := width * 0.5
	kit_casements(bays, [_g + 6.85, _g + 10.70], 2.38, 0.73,
			MPWIK_FRAME, MPWIK_GLASS, Bars.CROSS)
	kit_casements([bays[0], bays[2]], [_g + 2.18], 2.04, 0.67,
			MPWIK_FRAME, MPWIK_GLASS, Bars.CROSS)
	kit_lesenes(1.00, width - 1.00, _g + 5.25, _g + 13.62, 4, MPWIK_WALL.lightened(0.16), 0.48)
	kit_ribbon(middle - 3.32, middle + 3.32, _g + 14.55, 2.35, 1.34, MPWIK_FRAME, MPWIK_GLASS)
	kit_ledge(middle - 3.88, middle + 3.88, _g + 13.68, 0.78, MPWIK_ACCENT, 0.20)
	kit_canopy(middle, _g + 5.22, 4.0, 1.8, MPWIK_ACCENT, MPWIK_WALL)

	kit_ledge(0.05, middle - 2.30, _g - 0.25, 2.05, MPWIK_ACCENT, 0.07)
	kit_ledge(middle + 2.30, width - 0.05, _g - 0.25, 2.05, MPWIK_ACCENT, 0.07)
	# The course slabs form the stair treads. The wall collision remains on the signed ring.
	kit_ledge(middle - 2.28, middle + 2.28, _g - 0.45, 0.66, MPWIK_ACCENT, 1.83)
	for step: int in range(1, 6):
		kit_ledge(middle - 2.28, middle + 2.28, _g + step * 0.21, 0.21,
				MPWIK_ACCENT, 1.83 - step * 0.28)
	kit_gateway(middle, _g + 1.26, 3.13, 1.18, MPWIK_ACCENT, false)
	kit_face(0.09)
	kit_gateway(bays[2] + 0.64, _g + 0.12, 1.66, 0.47, MPWIK_ACCENT, false)
	kit_face(0.0)

	var pavement := _g
	_g = pavement + 1.26
	kit_lobby(middle - 1.05, middle + 1.05, 3.05, MPWIK_LOBBY, true)
	_g = pavement
	kit_face(0.13)
	kit_lesenes(middle - 0.65, middle + 0.65, _g + 1.36, _g + 4.31, 3, MPWIK_FRAME, 0.08)
	kit_face(0.20)
	kit_letters("WODA DLA MIASTA", middle, _g + 13.79, 0.54, MPWIK_FRAME)


# --- Stacja Filtrów Lindleya (docs/landmarks/specs/filtry.md) ---------------------------------

const FT_C := Vector2(-1951.0, 1206.0)
const FT_BUST := Vector2(-1937.0, 1226.0)
const FT_BRICK := Color("#a4543b")
const FT_TOWER_BRICK := Color("#984d3a")
const FT_TOWER_DARK := Color("#834232")
const FT_STONE := Color("#d7cab1")
const FT_IRON := Color("#3d4745")
const FT_SASH := Color("#b9b9aa")
const FT_WARM_GLASS := Color("#baa583")
const FT_LAMP := Color("#ffe1ab")
const FT_ZINC := Color("#606b6b")
const FT_CLAY := Color("#854838")
const FT_GRASS := Color("#78994e")
const FT_EAST := Vector2(0.9968, 0.0800)
const FT_SOUTH := Vector2(-0.0800, 0.9968)
const FT_FILTROWA := Vector2(0.9991, 0.0424)

# Line of the mapped precinct wall, in from the four roads. Its corners exclude nearby houses
# from both the footprint search and the replacement of ordinary city geometry.
const FT_BOUNDARY := [
	-2266.02, 1144.7, -1623.4, 1197.9, -1620.8, 1200.1, -1647.0, 1515.7,
	-1654.2, 1632.5, -1660.9, 1646.6, -1670.0, 1655.0, -1683.6, 1659.8,
	-2302.2, 1634.4, -2310.1, 1624.0, -2319.3, 1555.5, -2312.4, 1463.2,
	-2304.4, 1374.3, -2288.3, 1169.9, -2283.79, 1157.54,
]

# Rounded OSM footprint centres. Each profile is eave height, roof rise, and roof inset.
# The LoD2 roof grid and the photo attributions are in the spec's massing table.
const FT_PROFILES := {
	Vector2i(-1713, 1545): Vector3(3.5, 0, 0),  # Southeast kiosk
	Vector2i(-1724, 1518): Vector3(3.45, 0.35, 1.5),  # Southeast service range
	Vector2i(-1970, 1457): Vector3(10.5, 0, 0),  # Central valve house
	Vector2i(-1726, 1496): Vector3(4.2, 1.5, 2.4),  # East transverse service range
	Vector2i(-1916, 1523): Vector3(4.3, 0, 0),  # South yard annex 3
	Vector2i(-2095, 1620): Vector3(3.5, 0.3, 0.8),  # SW reservoir west headhouse
	Vector2i(-1908, 1510): Vector3(3.9, 0, 0),  # South yard north kiosk
	Vector2i(-1898, 1489): Vector3(4, 1.5, 2.9),  # Long south yard range
	Vector2i(-1969, 1435): Vector3(5, 0, 0),  # South central utility block
	Vector2i(-2096, 1568): Vector3(9.4, 0, 0),  # Southwest boiler/service range
	Vector2i(-1962, 1509): Vector3(5.4, 0.3, 1.3),  # South central pavilion
	Vector2i(-1943, 1520): Vector3(5.2, 0, 0),  # South yard annex 1
	Vector2i(-1895, 1526): Vector3(3.8, 0, 0),  # South yard annex 4
	Vector2i(-1929, 1522): Vector3(5.3, 0, 0),  # South yard annex 2
	Vector2i(-1837, 1540): Vector3(3.1, 0.4, 1.25),  # Southeast yard pavilion
	Vector2i(-1654, 1539): Vector3(4, 0, 0),  # Krzywickiego sentry/utility shelter
	Vector2i(-1663, 1208): Vector3(6.6, 0, 0),  # Northeast service house
	Vector2i(-1967, 1175): Vector3(4.55, 1.85, 1.8),  # Brick gatehouse
	Vector2i(-2021, 1635): Vector3(2.4, 0, 0),  # SW reservoir south headhouse east
	Vector2i(-2065, 1633): Vector3(2.6, 0, 0),  # SW reservoir south headhouse west
	Vector2i(-2054, 1278): Vector3(3.4, 0, 0),  # West inner lawn north headhouse
	Vector2i(-1838, 1249): Vector3(3.8, 0, 0),  # East technical yard kiosk
	Vector2i(-2099, 1274): Vector3(3.2, 0, 0),  # West outer lawn headhouse east
	Vector2i(-2182, 1267): Vector3(3.3, 0, 0),  # West outer lawn headhouse centre
	Vector2i(-2260, 1261): Vector3(3.3, 0, 0),  # West outer lawn headhouse west
	Vector2i(-2286, 1430): Vector3(5.4, 0, 0),  # West outer lawn southwest headhouse
	Vector2i(-2060, 1216): Vector3(3, 0, 0),  # Museum forecourt shed
	Vector2i(-1820, 1297): Vector3(3.2, 0, 0),  # East outer lawn headhouse west
	Vector2i(-1737, 1303): Vector3(3.2, 0, 0),  # East outer lawn headhouse centre
	Vector2i(-1649, 1311): Vector3(3.15, 0, 0),  # East outer lawn headhouse east
	Vector2i(-1800, 1495): Vector3(2.8, 0, 0),  # East cross lane kiosk
	Vector2i(-1686, 1498): Vector3(3.9, 0.3, 1.5),  # East small transverse range
	Vector2i(-1859, 1293): Vector3(3, 0, 0),  # East inner lawn north headhouse
	Vector2i(-1909, 1177): Vector3(3.6, 0, 0),  # Koszykowa service kiosk
	Vector2i(-1928, 1179): Vector3(4.55, 1.85, 1.8),  # Brick gatehouse
	Vector2i(-1898, 1640): Vector3(3, 0, 0),  # SE reservoir south substation
	Vector2i(-1942, 1638): Vector3(2.6, 0, 0),  # SE reservoir south headhouse
}

# Plateaus use their mapped outlines. The rows below retain the character of the earlier
# site meshes, with wider spacing for the small caps on the two dense eastern beds.
# First vent, count along, count across, pitches in the site frame, width, rise, brick.
const FT_VENT_ROWS := {
	Vector2i(-2206, 1177): [
		[Vector2(-2256.1, 1239.0), 5, 1, Vector2(40, 0), 0.95, 0.75, false],
		[Vector2(-2267.8, 1226.7), 2, 1, Vector2(32, 0), 2.6, 2.0, true],
	],
	Vector2i(-1759, 1240): [
		[Vector2(-1801.2, 1211.2), 5, 4, Vector2(22, 18), 0.92, 0.82, false],
	],
	Vector2i(-2187, 1358): [
		[Vector2(-2211.2, 1284.6), 2, 10, Vector2(52, 15.9), 1.24, 1.2, true],
		[Vector2(-2188.6, 1284.8), 1, 9, Vector2(0, 18), 2.15, 3.8, true],
	],
	Vector2i(-2060, 1359): [
		[Vector2(-2031.3, 1300.1), 1, 10, Vector2(0, 15.5), 1.2, 1.2, true],
		[Vector2(-2048.1, 1295.6), 1, 9, Vector2(0, 16), 0.95, 0.9, false],
	],
	Vector2i(-1867, 1374): [
		[Vector2(-1916.8, 1298.7), 6, 13, Vector2(10, 12.4), 0.93, 0.74, false],
	],
	Vector2i(-1742, 1395): [
		[Vector2(-1813.7, 1307.0), 13, 11, Vector2(13.25, 14.8), 0.9, 0.72, false],
		[Vector2(-1734.8, 1315.9), 1, 13, Vector2(0, 12.6), 1.7, 3.6, true],
	],
	Vector2i(-2055, 1590): [
		[Vector2(-2078.9, 1620.7), 6, 1, Vector2(16, 0), 0.93, 0.82, false],
	],
	Vector2i(-1917, 1585): [
		[Vector2(-1955.3, 1626.1), 6, 1, Vector2(16, 0), 0.93, 0.82, false],
	],
}
const FT_TOWER_PROFILE := [
	[-0.45, 5.25, FT_STONE], [1.5, 5.25, FT_TOWER_BRICK],
	[2.0, 4.98, FT_TOWER_BRICK], [33.5, 4.25, FT_TOWER_DARK],
	[35.6, 4.98, FT_TOWER_BRICK], [39.15, 5.16, FT_TOWER_DARK],
	[39.55, 5.25, FT_ZINC], [40.0, 4.9, FT_ZINC], [40.45, 2.0, FT_ZINC],
]
const FT_TOWER_SIDES := 24
const FT_OPENINGS := [
	[Vector2(-1960.63, 1169.64), Vector2(-1956.78, 1169.96)],
	[Vector2(-1937.90, 1171.50), Vector2(-1933.78, 1171.86)],
]


func _find_filtry() -> void:
	var precinct := _pts(FT_BOUNDARY)
	_add_site("filtry", [precinct])
	sites[-1]["parts"] = _parts_in(precinct, func(b: Dictionary) -> bool: return float(b["mh"]) < 39.0)
	sites[-1]["raw"] = _circle(FT_C, 5.25, 28)


func _build_filtry(site: Dictionary) -> void:
	_mode = M_STONE
	_ft_tower(site["raw"])
	for part: Dictionary in site["parts"]:
		var raw := _pts(part["p"])
		var at := _centre(raw)
		var key := Vector2i(roundi(at.x), roundi(at.y))
		var ring := kit_ccw(_simplify(raw, 0.29))
		if FT_VENT_ROWS.has(key):
			_ft_lawn(ring, FT_VENT_ROWS[key])
		else:
			_ft_building(ring, at, key, part)
	_ft_gates()
	_ft_bust()


func _ft_tower(footprint: PackedVector2Array) -> void:
	_g = _ground_under(footprint)
	kit_flood(FLOOD_CREAM)
	for i in FT_TOWER_PROFILE.size() - 1:
		var low: Array = FT_TOWER_PROFILE[i]
		var high: Array = FT_TOWER_PROFILE[i + 1]
		_frustum(_circle(FT_C, low[1], FT_TOWER_SIDES), _g + low[0],
				_circle(FT_C, high[1], FT_TOWER_SIDES), _g + high[0], low[2])
	_cap(_circle(FT_C, 2.0, FT_TOWER_SIDES), _g + 40.45, FT_ZINC)
	_prism(_circle(FT_C, 1.95, 12), _g + 40.45, _g + 42.0, FT_ZINC, FT_IRON)
	kit_ledge_ring(_circle(FT_C, 4.98, FT_TOWER_SIDES), _g + 2.0, 0.23, FT_STONE, 0.15)
	var tank := _circle(FT_C, 5.11, FT_TOWER_SIDES)
	for i in range(0, tank.size(), 2):
		var a := tank[i]
		var b := tank[i + 1]
		var width := kit_front_out(a, b, (a + b) * 0.5 - FT_C)
		kit_night("public_dark")
		kit_casement(width * 0.51, _g + 36.35, 1.8, 0.24, FT_SASH, PAL_GLASS_DARK, Bars.NONE, false)
		if i % 6 == 0:
			kit_face(-0.14)
			kit_pilaster(width * 0.13, _g + 35.72, _g + 38.95, FT_TOWER_DARK, 0.24, 0.27)
	for i in 4:
		var out := Vector2.from_angle(PI * 0.5 * i)
		var y := 10.3 if i % 2 == 1 else 22.8
		var shaft := _circle(FT_C, lerpf(4.98, 4.25, (y - 2.0) / 31.5), FT_TOWER_SIDES)
		var width := _ft_face(shaft, FT_C + out * 6.0)
		kit_casement(width * 0.5, _g + y, 1.75, 0.29, FT_STONE, PAL_GLASS_DARK, Bars.MULLION, false)
	var door := _ft_face(_circle(FT_C, 5.25, FT_TOWER_SIDES), FT_C + Vector2(0, 5.25))
	kit_gateway(door * 0.5, _g + 0.1, 2.65, 0.76, FT_STONE)
	_flood = false
	_collide(footprint)


## The named frontage point selects its mapped wall, including projections and clipped corners.
func _ft_face(ring: PackedVector2Array, at: Vector2) -> float:
	var edge := 0
	var distance := INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var d := at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, a, b))
		if d < distance:
			edge = i
			distance = d
	var a := ring[edge]
	var b := ring[(edge + 1) % ring.size()]
	var width := kit_front_out(a, b, _out(ring, a, b))
	kit_night("public_dark")
	return width


func _ft_hall_bays(width: float, rhythm: Array, sill: float, height: float, hw: float,
		bars := Bars.NONE) -> void:
	for u in kit_rhythm(0.0, width, rhythm):
		kit_tenement_window(u, _g + sill, height, hw, FT_SASH, FT_TOWER_DARK,
				Head.ARCH, PAL_GLASS_DARK, bars)


## Shape the large ranges individually. Small buildings share measured roof profiles or the
## low form seen along the edges of the slow-filter beds.
func _ft_building(ring: PackedVector2Array, at: Vector2, key: Vector2i, part: Dictionary) -> void:
	_g = map.terrain_height(at.x, at.y)
	var base := _ground_under(ring) - 0.5
	match key:
		Vector2i(-2017, 1227):
			_ft_technical(ring, base, true)
		Vector2i(-1891, 1239):
			_ft_technical(ring, base, false)
		Vector2i(-1744, 1601):
			_ft_rapid(ring, base)
		Vector2i(-2260, 1521):
			_prism(ring, base, _g + 10.9, FT_BRICK, FT_GRASS.darkened(0.12))
		Vector2i(-2131, 1535):
			_ft_west_hall(ring, base)
		Vector2i(-1849, 1198):
			_ft_admin(ring)
			_prism(ring, base, _g + 10.4, FT_BRICK, FT_ZINC)
			_ft_range(Vector2(-1855.2, 1188.18), FT_EAST, Vector2(15.1, 19.0),
					_g + 10.4, 10.4, 12.8, FT_BRICK, FT_ZINC, true)
		Vector2i(-1781, 1557):
			_prism(ring, base, _g + 10.4, FT_BRICK, FT_ZINC)
			_ft_range(Vector2(-1802.3, 1549.85), FT_FILTROWA, Vector2(41.0, 14.55),
					_g + 10.4, 10.4, 16.2, FT_BRICK, FT_ZINC)
		Vector2i(-2049, 1467):
			var width := _ft_face(ring, Vector2(-2047, 1478.5))
			_ft_hall_bays(width, [-1.1, 1, 1, 1, -0.85], 1.7, 2.75, 0.86)
			_prism(ring, base, _g + 6.5, FT_BRICK, FT_ZINC)
			_ft_range(Vector2(-2052.0, 1461.4), FT_FILTROWA, Vector2(26.5, 14.4),
					_g + 6.5, 13.0, 14.2, FT_BRICK, FT_ZINC, true)
		Vector2i(-2046, 1511):
			_ft_stepped_plant(base)
		Vector2i(-2050, 1183), Vector2i(-1963, 1358):
			_ft_service_house(ring, key, base)
		Vector2i(-1964, 1411):
			_prism(ring, base, _g + 8.9, FT_BRICK, FT_ZINC)
			_ft_range(Vector2(-1973.8, 1411.6), FT_EAST, Vector2(16.0, 4.5),
					_g + 8.9, 10.2, 11.4, FT_BRICK, FT_ZINC)
		Vector2i(-2209, 1493):
			_prism(ring, _g + float(part["mh"]), _g + 7.6, FT_STONE, FT_ZINC)
		Vector2i(-1967, 1175), Vector2i(-1928, 1179):
			_ft_lodge(ring, key.x < -1950)
			_ft_profile(ring, base, FT_PROFILES[key])
		_:
			var profile: Vector3 = FT_PROFILES.get(key, Vector3(1.92, 0.48, 0.85))
			if not FT_PROFILES.has(key):
				# The small repeated chambers get one dark leaf facing their service lane.
				var width := _ft_face(ring, at - FT_SOUTH * 4.0)
				kit_panes([width * 0.5], [_g + 0.12], 1.35, 1.52, FT_IRON, 0.05, false)
			_ft_profile(ring, base, profile)
	if float(part["mh"]) < 1.0:
		_collide(ring)


func _ft_profile(ring: PackedVector2Array, base: float, profile: Vector3) -> void:
	var eave := _g + profile.x
	var top := eave + profile.y
	if profile.y == 0.0:
		_prism(ring, base, eave, FT_BRICK, FT_ZINC)
		return
	var crown := _inset_ring(ring, profile.z)
	_prism(ring, base, eave, FT_BRICK, Color.TRANSPARENT)
	_slope(ring, ring, eave, crown, top, FT_ZINC)
	_cap(crown, top, FT_ZINC)


## A surveyed roof range. The corner and two dimensions follow the plan axes. The rise is
## supported by the main shell or by the range's own eave walls.
func _ft_range(corner: Vector2, axis: Vector2, size: Vector2, base: float, eave: float,
		ridge: float, wall: Color, roof: Color, hip := false) -> void:
	_o = corner
	_a = axis.normalized()
	_b = Vector2(-_a.y, _a.x)
	var ring := _rect(size.x * 0.5, size.y * 0.5, size.x * 0.5, size.y * 0.5)
	if base < _g + eave - 0.025:
		_prism(ring, base, _g + eave, wall, roof if eave == ridge else Color.TRANSPARENT)
	if ridge == eave:
		return
	if hip:
		_hip(size.x * 0.5, size.y * 0.5, size.x * 0.5, size.y * 0.5, _g + eave, ridge - eave, roof)
	elif size.x > size.y:
		_gable(0.0, size.x, size.y * 0.5, size.y * 0.5, _g + eave, ridge - eave, wall, roof)
	else:
		_o += _a * size.x
		_a = _b
		_b = Vector2(-_a.y, _a.x)
		_gable(0.0, size.y, size.x * 0.5, size.x * 0.5, _g + eave, ridge - eave, wall, roof)


func _ft_technical(ring: PackedVector2Array, base: float, museum: bool) -> void:
	var zinc := FT_ZINC.lightened(0.06)
	var eave := 6.95
	var low_front := Vector2(-2024, 1215.5) if museum else Vector2(-1878, 1227.6)
	var width := _ft_face(ring, low_front)
	_ft_hall_bays(width, [-0.42, 1, 1, -0.55, 1, 1, -0.42], 1.15, 3.75, 0.95, Bars.TEE)
	kit_shade(0.0, width, _g + eave - 0.18, 0.18, FT_BRICK)
	var corner := Vector2(-2007.3, 1209.59) if museum else Vector2(-1907.42, 1217.7)
	var wing_width := 12.8 if museum else 12.1
	width = kit_front_out(corner, corner + FT_EAST * wing_width, -FT_SOUTH)
	kit_night("public_dark")
	_ft_hall_bays(width, [-0.8, 1, 1, -0.8], 7.7, 2.65, 0.8, Bars.MULLION)
	if museum:
		width = _ft_face(ring, Vector2(-1995.55, 1224))
		var u := width * 0.43
		kit_flood(FLOOD_CREAM)
		kit_gateway(u, _g + 0.1, 3.1, 1.15, FT_STONE)
		_flood = false
		kit_lobby(u - 0.87, u + 0.87, 2.94, FT_WARM_GLASS, true)
		kit_shade(u - 1.36, u + 1.36, _g + 4.95, 0.17, FT_BRICK)
	_prism(ring, base, _g + eave, FT_BRICK, zinc)
	if museum:
		_ft_range(Vector2(-2039.28, 1214.37), FT_EAST, Vector2(15.76, 23.82),
				_g + eave, eave, 11.1, FT_BRICK, zinc)
		_ft_range(Vector2(-2023.53, 1215.63), FT_EAST, Vector2(15.73, 24.55),
				_g + eave, eave, 11.1, FT_BRICK, zinc)
		_ft_range(Vector2(-2007.3, 1209.59), FT_EAST, Vector2(12.8, 21.8),
				_g + eave, 12.6, 16.5, FT_BRICK, FT_ZINC, true)
	else:
		_ft_range(Vector2(-1895.78, 1226.21), FT_EAST, Vector2(16.02, 24.0),
				_g + eave, eave, 11.1, FT_BRICK, zinc)
		_ft_range(Vector2(-1879.8, 1227.61), FT_EAST, Vector2(16.05, 24.0),
				_g + eave, eave, 11.1, FT_BRICK, zinc)
		_ft_range(Vector2(-1907.42, 1217.7), FT_EAST, Vector2(12.1, 22.0),
				_g + eave, 12.5, 16.2, FT_BRICK, FT_ZINC, true)
		_ft_range(Vector2(-1909.30, 1239.70), FT_EAST, Vector2(12.1, 28.0),
				_g + eave, eave, 10.4, FT_BRICK, zinc)


func _ft_rapid(ring: PackedVector2Array, base: float) -> void:
	var width := _ft_face(ring, Vector2(-1767.0, 1620.0))
	var bays := kit_rhythm(0.0, width, [-0.7, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, -0.55,
			1, 1, 1, 1, -2.9])
	kit_casements(bays, [_g + 1.0], 2.45, 1.45, FT_SASH, PAL_GLASS_DARK, Bars.THIRDS, false)
	kit_ledge(0.22, width - 0.22, _g + 4.55, 0.28, FT_STONE)
	_prism(ring, base, _g + 5.1, FT_BRICK, FT_ZINC)
	var head := Vector2(-1830.80, 1578.15)
	var south := head + Vector2(-FT_FILTROWA.y, FT_FILTROWA.x) * 38.8
	width = kit_front_out(south, south + FT_FILTROWA * 22.5, FT_SOUTH)
	kit_night("public_dark")
	_ft_hall_bays(width, [-0.62, 1, 1, 1, -0.9], 6.3, 2.5, 1.12)
	_ft_range(Vector2(-1830.80, 1578.15), FT_FILTROWA, Vector2(22.5, 38.8),
			_g + 5.1, 11.2, 15.8, FT_BRICK, FT_CLAY, true)
	_ft_range(Vector2(-1809.32, 1592.35), FT_FILTROWA, Vector2(92.0, 12.0),
			_g + 5.1, 6.25, 10.0, FT_STONE, FT_ZINC)


func _ft_west_hall(ring: PackedVector2Array, base: float) -> void:
	var north := _pts([-2183.7, 1487.6, -2182.8, 1467.6, -2123.1, 1470.2, -2123.9, 1489.8])
	_prism(north, base, _g + 6.5, FT_STONE, FT_ZINC)
	var main := _largest(Geometry2D.clip_polygons(ring, north))
	var width := _ft_face(main, Vector2(-2202, 1553))
	_ft_hall_bays(width, [-1.35, 1, 1, 1, 1, 1, -0.85], 2.0, 3.6, 1.35)
	_prism(main, base, _g + 8.8, FT_STONE, FT_ZINC)
	_ft_range(Vector2(-2145.0, 1494.6), FT_FILTROWA, Vector2(16.5, 129.0),
			_g + 8.8, 11.6, 13.0, FT_STONE, FT_ZINC)


func _ft_stepped_plant(base: float) -> void:
	var axis := Vector2(-FT_FILTROWA.y, FT_FILTROWA.x)
	var south := Vector2(-2052.96, 1497.69) + axis * 13.65
	var width := kit_front_out(south, south + FT_FILTROWA * 43.6, axis)
	kit_night("public_dark")
	_ft_hall_bays(width, [-0.7, 1, 1, 1, -0.7], 5.2, 5.55, 1.38)
	_ft_range(Vector2(-2076.98, 1496.67), FT_FILTROWA, Vector2(24.0, 25.8),
			base, 9.9, 11.0, FT_BRICK, FT_ZINC)
	_ft_range(Vector2(-2052.96, 1497.69), FT_FILTROWA, Vector2(43.6, 13.65),
			base, 16.5, 17.4, FT_BRICK, FT_ZINC)
	_ft_range(Vector2(-2009.33, 1499.56), FT_FILTROWA, Vector2(17.1, 13.65),
			base, 26.3, 27.0, FT_BRICK, FT_ZINC)


func _ft_service_house(ring: PackedVector2Array, key: Vector2i, base: float) -> void:
	var west := key == Vector2i(-2050, 1183)
	var cap := 4.0 if west else 3.5
	_prism(ring, base, _g + cap, FT_BRICK, FT_ZINC)
	var corner := Vector2(-2054.95, 1173.48) if west else Vector2(-1968.55, 1349.39)
	_ft_range(corner, FT_EAST, Vector2(12.2, 14.0 if west else 14.4),
			_g + cap, 8.0 if west else 7.5, 8.0 if west else 7.5, FT_BRICK, FT_ZINC)


func _ft_lawn(ring: PackedVector2Array, rows: Array) -> void:
	_g = _ground_under(ring)
	var top := _g + 2.5
	var inner := _inset_ring(ring, 2.3)
	var box := _box_of([inner])
	var x := box.position.x
	while x < box.end.x:
		var z := box.position.y
		while z < box.end.y:
			if Geometry2D.is_point_in_polygon(Vector2(x, z), inner):
				top = maxf(top, map.terrain_height(x, z) + 0.24)
			z += 8.0
		x += 8.0
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var a := Vector3(ring[i].x, map.terrain_height(ring[i].x, ring[i].y) - 0.28, ring[i].y)
		var b := Vector3(ring[j].x, map.terrain_height(ring[j].x, ring[j].y) - 0.28, ring[j].y)
		var c := Vector3(inner[j].x, top, inner[j].y)
		var d := Vector3(inner[i].x, top, inner[i].y)
		var n := (b - a).cross(d - a).normalized()
		_quad(a, b, c, d, n if n.y > 0.0 else -n, FT_GRASS.darkened(0.16))
	_cap(inner, top, FT_GRASS)
	for row: Array in rows:
		_ft_vent_row(inner, top, row)


func _ft_vent_row(lawn: PackedVector2Array, top: float, row: Array) -> void:
	var first: Vector2 = row[0]
	var pitch: Vector2 = row[3]
	var width: float = row[4]
	var h: float = row[5]
	var brick: bool = row[6]
	for x in int(row[1]):
		for z in int(row[2]):
			_o = first + FT_EAST * (pitch.x * x) + FT_SOUTH * (pitch.y * z)
			if not Geometry2D.is_point_in_polygon(_o, lawn):
				continue
			# Keep the tall east row clear of the small caps in its grid.
			if not brick and pitch.x == 13.25 and x == 6:
				continue
			_a = FT_EAST
			_b = FT_SOUTH
			var r := width * 0.5
			var shaft := _rect(0.0, 0.0, r, r)
			if h <= 1.2:
				_prism(shaft, top - 0.03, top + h, FT_BRICK if brick else FT_STONE, FT_ZINC)
			else:
				var cap := _rect(0.0, 0.0, r + 0.12, r + 0.12)
				_prism(shaft, top - 0.03, top + h - 0.18, FT_BRICK, Color.TRANSPARENT)
				_prism(cap, top + h - 0.18, top + h, FT_IRON, FT_ZINC)


func _ft_lodge(ring: PackedVector2Array, west: bool) -> void:
	var north := Vector2(-1967.2, 1172.0) if west else Vector2(-1927.7, 1175.55)
	var width := _ft_face(ring, north)
	var bays := kit_rhythm(0.0, width, [-0.6, 1, 1, -0.6])
	kit_casements(bays, [_g + 1.15], 1.92, 0.48, FT_SASH, PAL_GLASS_DARK, Bars.TEE)
	kit_ledge(0.12, width - 0.12, _g + 4.2, 0.24, FT_STONE)
	var entry := Vector2(-1964.7, 1175.15) if west else Vector2(-1930.8, 1178.5)
	width = _ft_face(ring, entry)
	kit_gateway(width * 0.55, _g + 0.05, 2.4, 0.6, FT_STONE, false)


func _ft_admin(ring: PackedVector2Array) -> void:
	var width := _ft_face(ring, Vector2(-1847.3, 1185.94))
	var bays := kit_rhythm(0.0, width, [-1.3, 1, 1, -1.3])
	# There is a brick infill in the left arch when seen from Koszykowa.
	kit_tenement_window(bays[0], _g + 5.85, 1.52, 0.36, FT_TOWER_DARK, FT_TOWER_DARK,
			Head.ARCH, FT_BRICK.darkened(0.14), Bars.NONE)
	kit_tenement_window(bays[1], _g + 5.85, 1.52, 0.36, FT_SASH, FT_TOWER_DARK,
			Head.ARCH, PAL_GLASS_DARK, Bars.TEE)
	kit_ledge(0.12, width - 0.12, _g + 5.43, 0.28, FT_STONE, 0.18)
	kit_lesenes(0.1, width - 0.1, _g + 0.45, _g + 5.43, 3, FT_STONE.darkened(0.2), 0.32)


## The gaps already interrupt the mapped barrier runs. The gate leaves are open and the masonry
## returns sit inboard, clear of the road and of the ordinary barrier mesh.
func _ft_gates() -> void:
	for gap: Array in FT_OPENINGS:
		var start: Vector2 = gap[0]
		var end: Vector2 = gap[1]
		var axis := (end - start).normalized()
		var into_yard := Vector2(-axis.y, axis.x)
		var frame := start + into_yard * 0.52
		var span := start.distance_to(end)
		for u: float in [0.12, span - 0.12]:
			kit_front(frame, frame + axis * span)
			_g = map.terrain_height(_w(u, 0.0).x, _w(u, 0.0).y)
			var pillar := _rect(u, 0.0, 0.34, 0.35)
			_prism(pillar, _g - 0.36, _g + 2.9, FT_STONE, Color.TRANSPARENT)
			_lbox(u, 0.0, 0.43, 0.44, _g + 2.9, _g + 3.08, FT_STONE.lightened(0.08))
			var return_wall := _rect(u, 0.91, 0.2, 0.56)
			_prism(return_wall, _g - 0.2, _g + 1.05, FT_BRICK, FT_STONE)
			_collide(pillar)
			var front := _w(u, -0.35)
			var hinge := _w(u, 1.43)
			var swing := axis * (0.5 if u < span * 0.5 else -0.5)
			kit_front(hinge, hinge + into_yard + swing)
			_lbox(0.64, 0.0, 0.62, 0.045, _g + 1.45, _g + 1.55, FT_IRON)
			_lbox(0.64, 0.0, 0.62, 0.045, _g + 2.35, _g + 2.45, FT_IRON)
			for along: float in [0.06, 0.44, 0.83, 1.22]:
				_lbox(along, 0.0, 0.031, 0.035, _g + 1.05, _g + 2.5, FT_IRON)
			var width := kit_front_out(front - axis * 0.34, front + axis * 0.34, -into_yard)
			kit_lesenes(0.0, width, _g + 2.29, _g + 2.85, 1, FT_IRON, 0.39)
			kit_edge_line(Vector2(width * 0.5, _g + 2.48),
					Vector2(width * 0.5, _g + 2.72), FT_LAMP, 0.28)


func _ft_bust() -> void:
	var plinth := _circle(FT_BUST, 0.8, 8)
	_g = _ground_under(plinth)
	var bronze := Color("#3e4a44")
	_prism(plinth, _g - 0.2, _g + 1.9, FT_STONE, FT_STONE)
	_prism(_circle(FT_BUST, 0.45, 8), _g + 1.9, _g + 2.5, bronze, bronze)
	_prism(_circle(FT_BUST, 0.26, 8), _g + 2.5, _g + 2.95, bronze, bronze)


# --- Polskie Radio (Myśliwiecka 3/5/7, docs/landmarks/specs/polskie_radio.md) -------------------

## Polskie Radio headquarters on Myśliwiecka: a ~130 m pale-cream three-storey block with a wider
## cross-wing in the middle, regular tall window rhythm, steep grey hipped roofs with small dormers
## on both long slopes, two chimneys, and a simple stone-framed east entrance with a flat canopy,
## flagpole pair and white RADIO sign. Colours measured from refs/polskie_radio/ and the spec.
const PR_NAME := "Polskie Radio"
const PR_WALL := Color("#d8d0bd")       # pale cream render
const PR_PLINTH := Color("#a9a394")     # ground plinth band
const PR_CORNICE := Color("#e3ddcd")    # plain eave cornice
const PR_SURROUND := Color("#cfc6b1")   # entrance stone surround
const PR_FRAME := Color("#e6e3db")      # white window frames and sills
const PR_GLASS := Color("#4a5660")      # tall office window glass
const PR_ROOF := Color("#6c7277")       # steep grey slate hipped roof
const PR_CHIMNEY := Color("#8a7f74")    # roof chimney blocks
const PR_CANOPY := Color("#bfc3c6")     # flat entrance canopy
const PR_ENTRANCE_GLOW := Color("#e8d4a2")  # warm entrance glazing (M_PAVILION at night)
const PR_SIGN_WHITE := Color("#ffffff") # plain white RADIO letters (M_LAMP)
const PR_PLINTH_H := 0.8
const PR_EAVE_H := 10.9
const PR_ROOF_RISE := 3.6
const PR_BAY := 2.8


## Finds Polskie Radio's OSM landmark outline by name and registers a 0.5 m outward zone so the
## map's 10.9 m office prisms under the outline are replaced while outside sheds stay as they are.
func _find_polskie_radio() -> void:
	var raw := _landmark(PR_NAME)
	if raw.size() < 3:
		push_error("polskie_radio: landmark outline '%s' is missing from centrum.json" % PR_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("polskie_radio", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "polskie_radio":
		sites[-1]["raw"] = raw


## Simplifies `raw` to its main straight runs: rotates to an extreme corner so Douglas-Peucker
## keeps all true wing corners while dropping small bumps, merges near-collinear edges, and ensures
## counter-clockwise winding.
func _pr_simplify(raw: PackedVector2Array) -> PackedVector2Array:
	var c := _centre(raw)
	var start := 0
	var best_d := -1.0
	for i in raw.size():
		var d := raw[i].distance_squared_to(c)
		if d > best_d:
			best_d = d
			start = i
	var rot := PackedVector2Array()
	for i in raw.size():
		rot.append(raw[(start + i) % raw.size()])
	var cur := _simplify(rot, 1.9)
	if cur.size() < 3:
		cur = rot
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < 0.2 or d1.length() < 0.2:
				changed = true
				continue
			if d0.normalized().dot(d1.normalized()) > 0.996:
				changed = true
				continue
			next.append(p)
		cur = next
	if Geometry2D.is_polygon_clockwise(cur):
		cur.reverse()
	return cur if cur.size() >= 3 else raw


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _pr_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Builds Polskie Radio's headquarters: cream three-storey block with plinth and cornice rings,
## regular window grids on all faces, stone-framed east entrance with canopy, flagpoles and RADIO
## sign, steep grey hipped main and cross roofs with dormers and two chimneys, and full collision.
func _build_polskie_radio(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _pr_simplify(raw)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Establish the block's main frame: _a pointing north along the long axis, _b pointing east.
	var axis := Vector2(0.0, -1.0)
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		if e.length() > longest:
			longest = e.length()
			axis = e.normalized()
	if axis.y > 0.0:
		axis = -axis
	var east := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = east
	# Measure main bar and wider middle cross-wing extents in local (u north, v east).
	var u0 := INF
	var u1 := -INF
	for p in ring:
		var l := _local(p)
		u0 = minf(u0, l.x)
		u1 = maxf(u1, l.x)
	var vm0 := INF
	var vm1 := -INF
	var vw0 := INF
	var vw1 := -INF
	var um0 := INF
	var um1 := -INF
	for p in ring:
		var l := _local(p)
		vw0 = minf(vw0, l.y)
		vw1 = maxf(vw1, l.y)
		if absf(l.x) > (u1 - u0) * 0.35:
			vm0 = minf(vm0, l.y)
			vm1 = maxf(vm1, l.y)
	for p in ring:
		var l := _local(p)
		if l.y < vm0 - 1.5 or l.y > vm1 + 1.5:
			um0 = minf(um0, l.x)
			um1 = maxf(um1, l.x)
	# Main three-storey body prism, dark attic floor cap (5 cm below cornice top), plinth and cornice.
	_prism(ring, g - 0.5, g + PR_EAVE_H, PR_WALL, none, M_STONE)
	_cap(ring, g + PR_EAVE_H - 0.05, PR_ROOF.darkened(0.25))
	kit_ledge_ring(ring, g - 0.4, PR_PLINTH_H + 0.4, PR_PLINTH, 0.10)
	kit_cornice_ring(ring, g + PR_EAVE_H - 0.35, PR_CORNICE, 0.35, 0.40)
	# Dress every face of the simplified outline: entrance front, long wings, short ends and returns.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.5:
			continue
		var out := _out(ring, a, b)
		var mid_l := _local((a + b) * 0.5)
		var is_ew_face := absf(out.dot(east)) > 0.7
		var kind := "return"
		if is_ew_face and out.dot(east) > 0.7 and mid_l.y > vm1 + 1.5:
			kind = "entrance"
		elif is_ew_face and ln > 25.0:
			kind = "long"
		elif is_ew_face:
			kind = "west_wing"
		elif ln > 10.0:
			kind = "end"
		_pr_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = east
	# Steep grey hipped roof over the main bar and cross-wing, dormers along both long slopes, chimneys.
	_pr_roof(g, u0, u1, vm0, vm1, um0, um1, vw0, vw1)
	_collide(raw)
	_mode = M_STONE


## Dresses one straight facade of Polskie Radio with three rows of tall windows (1.3 x 2.0 m) using
## kit parts: hero entrance front and short ends use `kit_window_grid`, long wings use `kit_panes`
## with continuous pale sill ledges to stay within the 3,000-triangle L2 budget.
func _pr_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _pr_front_edge(a, b, out)
	var sills := [g + 1.40, g + 4.75, g + 8.10]
	match kind:
		"entrance":
			var bays := maxi(3, roundi((w - 1.2) / PR_BAY))
			if bays % 2 == 0:
				bays += 1
			var mid_bay := bays / 2
			kit_window_grid(0.8, w - 0.8, bays, sills, 2.0, Win.SILL, PR_FRAME, PR_GLASS, 0.65,
					[Vector2i(mid_bay, 0)])
			_pr_entrance(w * 0.5, g)
		"end":
			var bays := clampi(roundi((w - 4.0) / 5.5), 2, 4)
			kit_window_grid(2.4, w - 2.4, bays, sills, 2.0, Win.SILL, PR_FRAME, PR_GLASS, 0.65)
		"long", "west_wing":
			var margin := 0.9 if kind == "west_wing" else 1.2
			var bays := maxi(3, roundi((w - 2.0 * margin) / PR_BAY))
			var cols := _spread(margin, w - margin, bays)
			kit_panes(cols, sills, 1.3, 2.0, PR_GLASS, 0.06)
		_:
			var bays := maxi(1, roundi((w - 1.2) / PR_BAY))
			kit_panes(_spread(0.8, w - 0.8, bays), sills, 1.3, 2.0, PR_GLASS, 0.06)


## Builds the main entrance on Myśliwiecka: stone step and surround standing proud of the plinth,
## double-leaf kit_door with warm night-glowing glass (M_PAVILION), flat 2.0 m canopy on slim
## posts, twin flagpoles framing the risalit, and the white RADIO sign over the canopy.
func _pr_entrance(cu: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	# Entrance step and flanking stone surround jambs + lintel (#cfc6b1) standing clear of the plinth.
	_kbox(cu - 2.05, cu + 2.05, 0.14, 1.75, g - 0.4, g + 0.16, PR_PLINTH)
	_kbox(cu - 1.92, cu - 1.28, -0.02, 0.34, g - 0.3, g + 3.44, PR_SURROUND)
	_kbox(cu + 1.28, cu + 1.92, -0.02, 0.34, g - 0.3, g + 3.44, PR_SURROUND)
	_kbox(cu - 1.96, cu + 1.96, -0.02, 0.36, g + 3.45, g + 3.92, PR_SURROUND)
	# Double-leaf door (2.4 x 3.0 m) on a 0.18 m face proud of the 0.10 m plinth.
	kit_face(0.18)
	kit_door(cu, g + 0.16, 3.0, 1.20, PR_SURROUND, PAL_DARK_DOOR)
	# Warm glowing entrance glass panels (double leaf, M_PAVILION) 4 cm proud of the door leaf.
	_mode = M_PAVILION
	_wall(_w(cu - 1.06, 0.27), _w(cu - 0.08, 0.27), g + 0.36, g + 2.96, _b, PR_ENTRANCE_GLOW)
	_wall(_w(cu + 0.08, 0.27), _w(cu + 1.06, 0.27), g + 0.36, g + 2.96, _b, PR_ENTRANCE_GLOW)
	kit_face(0.0)
	_mode = M_STONE
	# Thin flat canopy 2.0 m deep (#bfc3c6) resting on two slender steel posts.
	_kbox(cu - 2.60, cu + 2.60, 0.02, 2.08, g + 3.94, g + 4.20, PR_CANOPY)
	for s: float in [-1.0, 1.0]:
		var pu := cu + s * 2.35
		_kbox(pu - 0.07, pu + 0.07, 1.80, 1.94, g - 0.2, g + 3.94, PAL_DARK_STEEL)
	# Dark signboard fascia on the canopy front and 0.7 m white RADIO letters (_usign, the shared sign helper).
	_kbox(cu - 2.00, cu + 2.00, 1.86, 2.00, g + 4.20, g + 5.14, PAL_DARK_STEEL)
	_usign("RADIO", cu, 2.08, g + 4.28, _b, 3.0, 0.72, PR_SIGN_WHITE)
	# Flagpole pair framing the outer edges of the entrance risalit, clear of the windows.
	for s: float in [-1.0, 1.0]:
		var fu := cu + s * 5.4
		var fv := 2.6
		_lbox(fu, fv, 0.22, 0.22, g - 0.3, g + 0.36, PR_PLINTH)
		_lbox(fu, fv, 0.05, 0.05, g + 0.36, g + 8.6, PAL_ALUMINIUM)
		_kbox(fu + 0.05, fu + 1.25, fv - 0.02, fv + 0.02, g + 8.05, g + 8.50, PAL_WHITE_STONE)
		_kbox(fu + 0.05, fu + 1.25, fv - 0.02, fv + 0.02, g + 7.60, g + 8.05, PAL_SIGNAL_RED)
	_mode = keep


## Builds Polskie Radio's steep grey hipped roofs (main N-S ridge and intersecting cross-wing
## ridge tucked cleanly into it), rows of kit_dormer along both long slopes, and two chimneys.
func _pr_roof(g: float, u0: float, u1: float, vm0: float, vm1: float,
		um0: float, um1: float, vw0: float, vw1: float) -> void:
	var eave := g + PR_EAVE_H
	var over := 0.35
	var cu := (u0 + u1) * 0.5
	var cv := (vm0 + vm1) * 0.5
	var hu := (u1 - u0) * 0.5 + over
	var hv := (vm1 - vm0) * 0.5 + over
	_mode = M_STONE
	# Main north-south hipped roof rising 3.6 m to its ridge.
	_hip(cu, cv, hu, hv, eave, PR_ROOF_RISE, PR_ROOF)
	# Cross hipped roof over the wider middle transept (8 cm below the main ridge so it tucks cleanly
	# into the main ridge with zero coplanar ridge-cap z-fighting).
	if um1 > um0 + 4.0 and vw1 > vw0 + 16.0:
		_hip((um0 + um1) * 0.5, (vw0 + vw1) * 0.5, (um1 - um0) * 0.5 + over,
				(vw1 - vw0) * 0.5 + over, eave, PR_ROOF_RISE - 0.08, PR_ROOF)
	# Rows of small dormers (kit_dormer) sitting low on both long slopes (5 on the longer south wing,
	# 4 on the north wing per side = 18 total), clear of the hip ends and cross-roof.
	var d_in := 1.95
	var slope_y := eave + PR_ROOF_RISE * (d_in / maxf(hv - 0.15, 1.0))
	var spans := [[u0 + hv + 2.5, um0 - 3.5, 5], [um1 + 3.5, u1 - hv - 2.5, 4]]
	for sp: Array in spans:
		var sa: float = sp[0]
		var sb: float = sp[1]
		var cnt: int = sp[2]
		if sb <= sa + 4.0:
			continue
		for du: float in _spread(sa, sb, cnt):
			for side: float in [-1.0, 1.0]:
				var at := _w(du, cv + side * (hv - d_in))
				kit_dormer(at, _b * side, slope_y, PR_ROOF.lightened(0.06), PR_FRAME, PR_GLASS)
	# Two masonry chimney blocks (#8a7f74) rising cleanly through the roof ridge on north and south wings.
	for ch_u: float in [lerpf(u0, um0, 0.5), lerpf(um1, u1, 0.5)]:
		_lbox(ch_u, cv, 0.65, 0.55, eave + PR_ROOF_RISE - 0.9, eave + PR_ROOF_RISE + 1.25, PR_CHIMNEY)
		_lbox(ch_u, cv, 0.78, 0.68, eave + PR_ROOF_RISE + 1.25, eave + PR_ROOF_RISE + 1.42, PR_CHIMNEY.darkened(0.18))


# --- Dom Poselski and Stary Dom Poselski (Wiejska 4/6/8, docs/landmarks/specs/dom_poselski.md) --

## Dom Poselski (the deputies' hotel, 1970s-80s): a stepped seven-storey grey concrete block
## (24.1 m) with long dark ribbon windows between pale spandrel bands, blank lighter-grey stair
## towers rising 2.5 m above the roof at outer corners, an inset dark-glazed ground floor with a
## south entrance canopy toward the Sejm, and a flat roof with a 0.8 m parapet and plant boxes.
## Colours from docs/landmarks/specs/dom_poselski.md and refs/dp_new/3dtiles/.
const DP_NAME := "Dom Poselski"
const DP_CONCRETE := Color("#a9aaa6")       # main concrete body
const DP_TOWER := Color("#b9b9b4")          # blank concrete service towers
const DP_SPANDREL := Color("#c3c4bf")       # pale horizontal spandrel bands
const DP_GLASS := Color("#2e3236")          # dark ribbon window glass
const DP_ROOF := Color("#8d969c")           # flat roof membrane
const DP_PLANT := Color("#6f767b")          # roof plant boxes
const DP_CANOPY := Color("#bfc3c6")         # south entrance flat canopy
const DP_ENTRANCE_GLOW := Color("#e8d4a2")  # warm entrance glazing (M_PAVILION at night)
const DP_PLINTH_H := 1.0
const DP_STOREY := 3.3
const DP_GROUND_H := 4.3                    # 1.0 m plinth + 3.3 m ground storey
const DP_H := 24.1                          # 1.0 + 7 * 3.3 m
const DP_TOWER_H := 26.6                    # 2.5 m above the 24.1 m main roof
const DP_PARAPET_H := 0.8

## Stary Dom Poselski (1930s, built with the Sejm): six storeys of cream stone (22.5 m) over a
## two-storey rusticated base (7.0 m), dense vertical windows on 2.6 m bays round both straight
## faces and curved corners, a big rounded west corner on Wiejska, a round east drum rising to
## 24.5 m by the Sejm hall, a Wiejska double-leaf entrance, and a low grey hipped roof (2.5 m)
## with dormers and three chimneys. Colours from docs/landmarks/specs/dom_poselski.md and refs/dp_old/.
const SDP_NAME := "Stary Dom Poselski"
const SDP_STONE := Color("#ddd6c6")         # upper cream stone body and cornice
const SDP_BASE := Color("#cfc7b5")          # rusticated two-storey base
const SDP_FRAME := Color("#ece8de")         # white window frames and sills
const SDP_GLASS := Color("#4a5660")         # vertical window glass
const SDP_ROOF := Color("#74797b")          # low grey hipped roof and drum cap
const SDP_CHIMNEY := Color("#8a7f74")       # masonry chimney stacks
const SDP_ENTRANCE_GLOW := Color("#e8d4a2") # warm Wiejska entrance glass (M_PAVILION at night)
const SDP_BASE_H := 7.0
const SDP_EAVE_H := 22.5
const SDP_ROOF_RISE := 2.5
const SDP_DRUM_TOP := 24.5
const SDP_BAY := 2.6


## Finds Dom Poselski's OSM landmark outline by name and registers a 0.5 m outward zone so the
## map's 24.1 m hotel prism under it is replaced while the Sejm and neighbours stay untouched.
func _find_dom_poselski() -> void:
	var raw := _landmark(DP_NAME)
	if raw.size() < 3:
		push_error("dom_poselski: landmark outline '%s' is missing from centrum.json" % DP_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("dom_poselski", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "dom_poselski":
		sites[-1]["raw"] = raw


## Cleans `raw` into straight runs by dropping edges shorter than `min_edge` and collinear nodes
## (dot > `col_dot`), then ensures counter-clockwise winding. Preserves curved arcs when `col_dot`
## is strict (0.9985 drops < 3 deg bends while keeping ~9 deg quarter-circle segments intact).
func _dp_clean_ring(raw: PackedVector2Array, min_edge: float, col_dot: float) -> PackedVector2Array:
	var cur := PackedVector2Array(raw)
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < min_edge:
				changed = true
				continue
			if d1.length() > 0.001 and d0.normalized().dot(d1.normalized()) > col_dot:
				changed = true
				continue
			next.append(p)
		cur = next
	if Geometry2D.is_polygon_clockwise(cur):
		cur.reverse()
	return cur if cur.size() >= 3 else raw


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _dp_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Computes Dom Poselski's five 6 x 6 m blank concrete service towers as local Rect2 footprints
## (u, v) measured directly from `ring` (never hardcoded offsets) and anchored slightly proud of the
## outer wing corners and stair-core projections so they never z-fight and cleanly cut the ribbons.
func _dp_tower_rects(ring: PackedVector2Array) -> Array[Rect2]:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Measure the north-central step (east end of the v == lo.y edge), NE wing north edge,
	# west spine stair bump (its exact min/max v), and SE spine corner directly from `ring`.
	var nc_u1 := -INF
	var ne_v0 := INF
	var wb_u0 := INF
	var wb_v0 := INF
	var wb_v1 := -INF
	var se_u := -INF
	var se_v := -INF
	for p in ring:
		var l := _local(p)
		if l.y < lo.y + 1.0:
			nc_u1 = maxf(nc_u1, l.x)
		if l.x > hi.x - 15.0:
			ne_v0 = minf(ne_v0, l.y)
		if l.x > lo.x + 10.0 and l.x < hi.x - 20.0 and l.y > lo.y + 30.0 and l.y < hi.y - 25.0:
			wb_u0 = minf(wb_u0, l.x)
		if l.x > hi.x - 35.0 and l.y > hi.y - 12.0 and l.y < hi.y - 3.0:
			se_u = maxf(se_u, l.x)
			se_v = maxf(se_v, l.y)
	for p in ring:
		var l := _local(p)
		if wb_u0 < INF and absf(l.x - wb_u0) < 0.8 and l.y > lo.y + 30.0 and l.y < hi.y - 25.0:
			wb_v0 = minf(wb_v0, l.y)
			wb_v1 = maxf(wb_v1, l.y)
	var towers: Array[Rect2] = []
	# 1. North-west wing outer corner.
	towers.append(Rect2(lo.x - 0.22, lo.y - 0.22, 6.2, 6.2))
	# 2. North-central stair projection (measured at the east end of the north-most edge).
	if nc_u1 > lo.x + 10.0:
		towers.append(Rect2(nc_u1 - 6.0, lo.y - 0.22, 6.22, 6.2))
	# 3. North-east wing outer corner.
	if ne_v0 < INF:
		towers.append(Rect2(hi.x - 5.98, ne_v0 - 0.22, 6.2, 6.2))
	# 4. West central spine stair core projection (measured from its actual bump vertices).
	if wb_u0 < INF and wb_v1 > wb_v0 + 2.0:
		towers.append(Rect2(wb_u0 - 0.22, wb_v0 - 0.22, 5.8, (wb_v1 - wb_v0) + 0.44))
	# 5. South-east spine corner facing the Sejm courtyard.
	if se_u > -INF and se_v > -INF:
		towers.append(Rect2(se_u - 5.8, se_v - 5.98, 6.02, 6.2))
	return towers


## Splits face span [0, w] along world edge a->b into sub-intervals clear of `towers` (grown by
## `pad`), so ribbons and spandrels stop cleanly against every blank service tower.
func _dp_free_spans(a: Vector2, b: Vector2, out: Vector2, w: float, towers: Array[Rect2],
		block_o: Vector2, block_a: Vector2, block_b: Vector2, pad := 0.35) -> Array[Vector2]:
	var spans: Array[Vector2] = [Vector2(0.35, w - 0.35)]
	if w <= 0.7:
		return []
	var dir := (b - a) / w
	for tr in towers:
		var grown := tr.grow(pad)
		var next: Array[Vector2] = []
		for sp in spans:
			var t0 := sp.x
			var t1 := sp.y
			# Sample along the span to find where the face passes through or along this tower box.
			var steps := maxi(8, ceili((t1 - t0) / 0.5))
			var in_free := false
			var seg_start := t0
			for k in steps + 1:
				var t := lerpf(t0, t1, float(k) / float(steps))
				var wp := a + dir * t + out * 0.08
				var d := wp - block_o
				var lp := Vector2(d.dot(block_a), d.dot(block_b))
				var blocked := grown.has_point(lp)
				if not blocked and not in_free:
					seg_start = t
					in_free = true
				elif blocked and in_free:
					if t - seg_start > 1.2:
						next.append(Vector2(seg_start, t))
					in_free = false
			if in_free and t1 - seg_start > 1.2:
				next.append(Vector2(seg_start, t1))
		spans = next
		if spans.is_empty():
			break
	return spans


## Builds Dom Poselski: inset dark-glazed ground floor with south Sejm entrance and flat canopy,
## six upper storeys of dark ribbon windows (kit_panes) over pale spandrel ledges (kit_ledge),
## five blank concrete service towers rising to 26.6 m with cap ledges, flat roof with 0.8 m
## parapet and rooftop plant boxes, and full outline collision.
func _build_dom_poselski(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _dp_clean_ring(raw, 0.5, 0.996)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Align block frame to the building's dominant east-west axis (+u east, +v south).
	var axis := Vector2(1.0, 0.0)
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		if e.length() > longest and absf(e.x) > absf(e.y):
			longest = e.length()
			axis = e.normalized()
	if axis.x < 0.0:
		axis = -axis
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var towers := _dp_tower_rects(ring)
	var g_top := g + DP_GROUND_H
	var roof_y := g + DP_H
	# Ground floor set back 1.0 m under the overhanging upper body, sealed by a concrete soffit.
	var inset := _largest(Geometry2D.offset_polygon(ring, -1.0, Geometry2D.JOIN_MITER))
	if inset.size() < 3:
		inset = ring
	_prism(inset, g - 0.5, g_top, DP_CONCRETE.darkened(0.08), none, M_STONE)
	kit_ledge_ring(inset, g - 0.4, DP_PLINTH_H + 0.4, DP_CONCRETE.darkened(0.20), 0.08)
	_soffit(ring, g_top, DP_CONCRETE.darkened(0.24))
	# Upper body (4.3 - 24.1 m) in light grey concrete, capped at roof membrane height.
	_prism(ring, g_top, roof_y, DP_CONCRETE, DP_ROOF, M_STONE, M_STONE)
	# Identify the south-most entrance face toward the Sejm complex.
	var south_i := -1
	var best_v := -INF
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 12.0:
			continue
		if _out(ring, a, b).dot(south) > 0.8:
			var mv := _local((a + b) * 0.5).y
			if mv > best_v:
				best_v = mv
				south_i = i
	# Build the five blank concrete service towers (0 - 26.6 m) with thin cap ledges.
	for tr in towers:
		var t_ring := _lrect(tr)
		_prism(t_ring, g - 0.5, g + DP_TOWER_H, DP_TOWER, DP_ROOF.darkened(0.06), M_STONE, M_STONE)
		kit_ledge_ring(t_ring, g + DP_TOWER_H - 0.35, 0.35, DP_TOWER.lightened(0.06), 0.14)
	# Dress every straight face of the upper body with 6 storeys of pale spandrels + dark ribbons.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.2:
			continue
		var out := _out(ring, a, b)
		var w := _dp_front_edge(a, b, out)
		var fa := _o
		var fb := _o + _a * w
		var spans := _dp_free_spans(fa, fb, out, w, towers, block_o, axis, south)
		for sp in spans:
			var u0 := sp.x
			var u1 := sp.y
			var slen := u1 - u0
			var cols := _spread(u0 + 0.08, u1 - 0.08, maxi(1, roundi((slen - 0.16) / 1.5)))
			var pane_w := clampf((slen - 0.16) / float(cols.size()) - 0.09, 0.70, 1.42)
			var win_rows: Array[float] = []
			for fl in 6:
				var fy := g_top + float(fl) * DP_STOREY
				kit_ledge(u0, u1, fy, 1.32, DP_SPANDREL, 0.09)
				win_rows.append(fy + 1.44)
			kit_panes(cols, win_rows, pane_w, 1.54, DP_GLASS, 0.06)
			# Ground floor dark glass and structural overhang piers on street faces.
			if i == south_i:
				_dp_entrance(u0, u1, g)
			else:
				kit_face(-1.0)
				kit_panes(cols, [g + DP_PLINTH_H + 0.35], pane_w, 2.55, DP_GLASS, 0.06)
				kit_face(0.0)
				if slen >= 8.0:
					var n_piers := maxi(2, roundi(slen / 11.0))
					for k in range(1, n_piers):
						var pu := lerpf(u0, u1, float(k) / float(n_piers))
						_kbox(pu - 0.32, pu + 0.32, -1.04, -0.04, g - 0.4, g_top - 0.02, DP_CONCRETE.darkened(0.06))
		_o = block_o
		_a = axis
		_b = south
	# Flat roof parapet (0.8 m tall) and rooftop plant boxes clear of the service towers.
	_dp_roof(ring, towers, g, roof_y)
	_collide(raw)
	_mode = M_STONE


## Builds Dom Poselski's south ground-floor entrance toward the Sejm: three kit_shop_bay openings
## on the inset ground wall with warm night-glowing M_PAVILION glass, flanked by concrete piers,
## and a thin flat 2.5 m deep canopy (#bfc3c6) on two slender steel posts.
func _dp_entrance(u0: float, u1: float, g: float) -> void:
	var keep := _mode
	var cu := (u0 + u1) * 0.5
	var avail := u1 - u0
	var bay_hw := clampf(avail * 0.14, 1.1, 1.65)
	var step := bay_hw * 2.0 + 0.55
	kit_face(-1.0)
	for k: int in [-1, 0, 1]:
		var bu := cu + float(k) * step
		if bu - bay_hw < u0 + 0.3 or bu + bay_hw > u1 - 0.3:
			continue
		kit_shop_bay(bu, g + 0.15, g + 3.45, bay_hw, DP_SPANDREL, DP_GLASS)
		# Warm entrance glass (M_PAVILION) 4 cm proud of kit_shop_bay's pane so it glows at night.
		_mode = M_PAVILION
		_wall(_w(bu - bay_hw + 0.12, -0.91), _w(bu + bay_hw - 0.12, -0.91), g + 0.25, g + 3.35, _b, DP_ENTRANCE_GLOW)
		_mode = M_STONE
	kit_face(0.0)
	# Thin flat canopy projecting 2.5 m from the inset ground wall (v = -1.0 to +1.5) on slim posts.
	var cw := minf(avail * 0.46, 5.8)
	_kbox(cu - cw, cu + cw, -1.02, 1.50, g + 3.70, g + 4.02, DP_CANOPY)
	_kbox(cu - cw - 0.06, cu + cw + 0.06, -1.02, 1.56, g + 4.02, g + 4.12, DP_CANOPY.darkened(0.18))
	for s: float in [-1.0, 1.0]:
		var pu := cu + s * (cw - 0.40)
		_kbox(pu - 0.12, pu + 0.12, 1.16, 1.40, g - 0.3, g + 3.70, PAL_DARK_STEEL)
	_mode = keep


## Builds Dom Poselski's 0.8 m perimeter roof parapet with pale coping and rooftop plant boxes
## (2 x 4 m, 1.8 m tall, #6f767b) plus low vent housings strictly inside the roof and clear of towers.
func _dp_roof(ring: PackedVector2Array, towers: Array[Rect2], g: float, roof_y: float) -> void:
	_mode = M_STONE
	var inner := _largest(Geometry2D.offset_polygon(ring, -0.35, Geometry2D.JOIN_MITER))
	_prism(ring, roof_y, roof_y + DP_PARAPET_H, DP_SPANDREL, Color(0, 0, 0, 0), M_STONE)
	if inner.size() >= 3:
		# Inner face of parapet and thin coping ring on top (reversed winding turns walls inward).
		var rev := PackedVector2Array(inner)
		rev.reverse()
		_prism(rev, roof_y + 0.02, roof_y + DP_PARAPET_H, DP_CONCRETE.darkened(0.10), Color(0, 0, 0, 0), M_STONE)
	kit_ledge_ring(ring, roof_y + DP_PARAPET_H - 0.14, 0.14, DP_SPANDREL.lightened(0.04), 0.12)
	# Six plant boxes (2 x 4 m, 1.8 m tall) and three low vent housings across the roof.
	var candidates := [
		[Vector4(-15.5, -24.5, 2.0, 1.0), 1.8, DP_PLANT],   # NW wing plant box
		[Vector4(11.0, -21.0, 2.0, 1.0), 1.8, DP_PLANT],    # N central bar plant box
		[Vector4(23.5, -18.5, 2.0, 1.0), 1.8, DP_PLANT],    # NE wing plant box
		[Vector4(-0.5, -12.0, 1.0, 2.0), 1.8, DP_PLANT],    # central spine north plant box
		[Vector4(-0.5, 10.5, 1.0, 2.0), 1.8, DP_PLANT],     # central spine south plant box
		[Vector4(-5.5, 27.5, 2.0, 1.0), 1.8, DP_PLANT],     # south wing plant box
		[Vector4(-15.5, -19.5, 1.1, 0.7), 1.0, DP_PLANT.lightened(0.08)],  # NW vent housing
		[Vector4(16.5, -13.5, 1.2, 0.7), 1.0, DP_PLANT.lightened(0.08)],   # NE vent housing
		[Vector4(-4.0, 20.5, 0.8, 1.2), 1.1, DP_PLANT.lightened(0.08)],    # south spine vent
	]
	for item: Array in candidates:
		var cb: Vector4 = item[0]
		var bh: float = item[1]
		var col: Color = item[2]
		var box_r := Rect2(cb.x - cb.z, cb.y - cb.w, cb.z * 2.0, cb.w * 2.0)
		var blocked := false
		for tr in towers:
			if tr.grow(0.6).intersects(box_r):
				blocked = true
				break
		if blocked:
			continue
		var corners := _rect(cb.x, cb.y, cb.z + 0.6, cb.w + 0.6)
		var ok := true
		for c_pt in corners:
			if not Geometry2D.is_point_in_polygon(c_pt, ring):
				ok = false
				break
		if not ok:
			continue
		_lbox(cb.x, cb.y, cb.z, cb.w, roof_y, roof_y + bh, col, M_STONE, col.darkened(0.12))
		_lbox(cb.x, cb.y, cb.z + 0.08, cb.w + 0.08, roof_y + bh, roof_y + bh + 0.14, col.lightened(0.08))


## Finds Stary Dom Poselski's OSM landmark outline by name and registers a 0.5 m outward zone so
## the map's 22.5 m block and 22-24.5 m east drum under it are replaced while the Sejm stays clear.
func _find_stary_dom_poselski() -> void:
	var raw := _landmark(SDP_NAME)
	if raw.size() < 3:
		push_error("stary_dom_poselski: landmark outline '%s' is missing from centrum.json" % SDP_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	# Find the east-corner round drum (min_height >= 20 m) dynamically inside the outline, not by index.
	var drum_parts := _parts_in(zone, func(b: Dictionary) -> bool:
			return float(b.get("mh", 0.0)) >= 20.0 and float(b.get("h", 0.0)) >= 23.0)
	var drum_ring := PackedVector2Array()
	if not drum_parts.is_empty():
		drum_ring = _pts(drum_parts[0]["p"])
	_add_site("stary_dom_poselski", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "stary_dom_poselski":
		sites[-1]["raw"] = raw
		sites[-1]["drum"] = drum_ring


## Builds Stary Dom Poselski: cream stone six-storey block on its round-cornered outline with a
## two-storey rusticated base (kit_bands) and 7.0 m string course, dense vertical windows on every
## face and round both curved corners, double-leaf Wiejska entrance with warm night glow, 22.5 m
## cornice ring, low grey hipped roof with dormers and three chimneys, east round drum to 24.5 m,
## and full outline collision.
func _build_stary_dom_poselski(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	# Keep round corners round (>= 8 segments per quarter circle) while merging straight runs.
	var ring := _dp_clean_ring(raw, 0.35, 0.9985)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Main north-bar frame: +u east along the longest north edge, +v south into the courtyard.
	var axis := Vector2(1.0, 0.0)
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		if e.length() > longest and absf(e.x) > absf(e.y):
			longest = e.length()
			axis = e.normalized()
	if axis.x < 0.0:
		axis = -axis
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	# Two-storey rusticated base (0 - 7.0 m), upper cream stone body (7.0 - 22.5 m), attic floor cap.
	_prism(ring, g - 0.5, g + SDP_BASE_H, SDP_BASE, none, M_STONE)
	_prism(ring, g + SDP_BASE_H, g + SDP_EAVE_H, SDP_STONE, none, M_STONE)
	_cap(ring, g + SDP_EAVE_H - 0.05, SDP_ROOF.darkened(0.18))
	# Ground plinth lip, 7.0 m string course ring, and 22.5 m main cornice ring.
	kit_ledge_ring(ring, g - 0.4, 0.95, SDP_BASE.darkened(0.10), 0.08)
	kit_ledge_ring(ring, g + SDP_BASE_H - 0.16, 0.32, SDP_FRAME, 0.14)
	kit_cornice_ring(ring, g + SDP_EAVE_H - 0.40, SDP_STONE, 0.40, 0.45)
	# Identify the long angled Wiejska street face (facing SW, length > 20 m) and the north central risalit.
	var wiejska_dir := Vector2(-0.78, 0.62).normalized()
	var wiejska_i := _edge_facing(ring, wiejska_dir, 20.0)
	var sills := [g + 1.15, g + 4.20, g + 8.05, g + 11.60, g + 15.15, g + 18.70]
	var win_h := [2.20, 2.05, 2.20, 2.20, 2.15, 1.95]
	# Group consecutive short curved edges into arcs so curved corners get evenly spaced windows
	# and continuous base rustication bands without overlapping sills.
	var n := ring.size()
	var is_curve: Array[bool] = []
	for i in n:
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var ln := a.distance_to(b)
		var prev_e := (a - ring[(i + n - 1) % n]).normalized()
		var cur_e := (b - a).normalized()
		var next_e := (ring[(i + 2) % n] - b).normalized()
		var d0 := prev_e.dot(cur_e)
		var d1 := cur_e.dot(next_e)
		is_curve.append(ln >= 0.3 and ln <= 2.3 and ((d0 > 0.78 and d0 < 0.998) or (d1 > 0.78 and d1 < 0.998)))
	# Dress every straight edge (length >= 4.5 m) with kit_window_grid or kit_panes + sill ledges.
	for i in n:
		if is_curve[i]:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % n]
		var ln := a.distance_to(b)
		if ln < 4.5:
			continue
		var out := _out(ring, a, b)
		var mid_l := _local((a + b) * 0.5)
		var kind := "courtyard"
		if i == wiejska_i:
			kind = "wiejska"
		elif out.dot(-south) > 0.8 and mid_l.y < -12.0:
			kind = "north_risalit"
		elif out.dot(-south) > 0.8 or out.dot(axis) > 0.8:
			kind = "outer_long"
		elif ln > 12.0 and (mid_l.y > 16.0 or mid_l.x < -25.0):
			kind = "end"
		_sdp_dress_face(a, b, out, g, sills, win_h, kind)
		_o = block_o
		_a = axis
		_b = south
	# Dress the two outer rounded corners (west Wiejska corner and east drum corner).
	_sdp_dress_curves(ring, is_curve, g, sills, win_h, block_o, axis, south)
	_o = block_o
	_a = axis
	_b = south
	# Low hipped grey roof (2.5 m), dormers on street slopes, three chimney stacks, and east drum.
	var drum_ring: PackedVector2Array = site.get("drum", PackedVector2Array())
	_sdp_roof_and_drum(ring, drum_ring, wiejska_i, g, block_o, axis, south)
	_collide(raw)
	_mode = M_STONE


## Dresses one straight face of Stary Dom Poselski: base rustication via kit_bands on outer faces,
## dense 2.6 m bay windows (hero Wiejska and north risalit use kit_window_grid with Win.SILL,
## other faces use kit_panes with crisp white kit_ledge sill bands to stay under 7,000 triangles),
## and the double-leaf Wiejska entrance door.
func _sdp_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, sills: Array, win_h: Array,
		kind: String) -> void:
	var w := _dp_front_edge(a, b, out)
	var margin := 1.1
	var bays := maxi(2, roundi((w - 2.0 * margin) / SDP_BAY))
	if kind == "wiejska":
		if bays % 2 == 0:
			bays += 1
		var mid_bay := bays / 2
		var centres := _spread(margin, w - margin, bays)
		var cu: float = centres[mid_bay]
		# Rusticated two-storey base grooves (kit_bands) split cleanly around the entrance surround.
		if cu - 2.1 > 0.4:
			kit_bands(0.15, cu - 2.05, g + 0.4, g + SDP_BASE_H - 0.25, 1.8, SDP_BASE)
		if w - (cu + 2.1) > 0.4:
			kit_bands(cu + 2.05, w - 0.15, g + 0.4, g + SDP_BASE_H - 0.25, 1.8, SDP_BASE)
		# Hero Wiejska windows with white sills and crisp white sash crosses.
		for fl in sills.size():
			var sy: float = sills[fl]
			var sh: float = win_h[fl]
			for k in bays:
				if fl == 0 and k == mid_bay:
					continue
				kit_window(centres[k], sy, sh, Win.SILL, SDP_FRAME, SDP_GLASS, 0.65, SDP_FRAME)
		_sdp_entrance(cu, g)
		return
	if kind == "north_risalit" or kind == "outer_long" or kind == "end":
		kit_bands(0.15, w - 0.15, g + 0.4, g + SDP_BASE_H - 0.25, 1.8, SDP_BASE)
	var cols := _spread(margin, w - margin, bays)
	for fl in sills.size():
		var sy: float = sills[fl]
		var sh: float = win_h[fl]
		kit_ledge(margin - 0.5, w - margin + 0.5, sy - 0.20, 0.16, SDP_FRAME, 0.13)
		kit_panes(cols, [sy], 1.30, sh, SDP_GLASS, 0.06)


## Places windows and rustication grooves around Stary Dom Poselski's outer curved corners
## (west Wiejska quarter drum and east corner drum), skipping the tight concave courtyard corner.
func _sdp_dress_curves(ring: PackedVector2Array, is_curve: Array[bool], g: float, sills: Array,
		win_h: Array, block_o: Vector2, axis: Vector2, south: Vector2) -> void:
	var n := ring.size()
	# Find contiguous runs of curved edges.
	var start := 0
	while start < n and is_curve[start]:
		start += 1
	if start == n:
		return
	var idx := 0
	while idx < n:
		var e_i := (start + idx) % n
		if not is_curve[e_i]:
			idx += 1
			continue
		var arc: Array[int] = []
		while idx < n and is_curve[(start + idx) % n]:
			arc.append((start + idx) % n)
			idx += 1
		if arc.size() < 4:
			continue
		# Measure total arc length and check convexity (skip the tight inner courtyard curve).
		var total_len := 0.0
		var cum: Array[float] = [0.0]
		for ai in arc:
			total_len += ring[ai].distance_to(ring[(ai + 1) % n])
			cum.append(total_len)
		if total_len < 6.0:
			continue
		# Base rustication grooves wrapping smoothly along each curve segment.
		for ai in arc:
			var ea := ring[ai]
			var eb := ring[(ai + 1) % n]
			var out := _out(ring, ea, eb)
			var seg_w := _dp_front_edge(ea, eb, out)
			kit_bands(0.0, seg_w, g + 0.4, g + SDP_BASE_H - 0.25, 2.1, SDP_BASE)
		# Evenly spaced windows (~2.2-2.4 m arc pitch) centred on local curve chords.
		var n_wins := clampi(roundi(total_len / 2.3), 3, 5)
		var is_west := (_local(ring[arc[0]]).x < 0.0)
		for wk in n_wins:
			var target_s := total_len * (float(wk) + 0.5) / float(n_wins)
			var seg_k := 0
			while seg_k < arc.size() - 1 and cum[seg_k + 1] < target_s:
				seg_k += 1
			var ai := arc[seg_k]
			var ea := ring[ai]
			var eb := ring[(ai + 1) % n]
			var seg_l := ea.distance_to(eb)
			var t := clampf((target_s - cum[seg_k]) / maxf(seg_l, 0.01), 0.0, 1.0)
			var pos := ea.lerp(eb, t)
			var out := _out(ring, ea, eb)
			var tang := Vector2(-out.y, out.x)
			_o = pos
			_a = tang
			_b = out
			kit_face(0.03)
			var hw := 0.54 if is_west else 0.50
			for fl in sills.size():
				kit_window(0.0, float(sills[fl]), float(win_h[fl]), Win.SILL, SDP_FRAME, SDP_GLASS,
						hw, SDP_FRAME if is_west else Color(0, 0, 0, 0))
			kit_face(0.0)
		_o = block_o
		_a = axis
		_b = south


## Builds Stary Dom Poselski's Wiejska entrance: stone surround standing proud of the rusticated
## base, double-leaf kit_door (2.4 x 3.2 m), and warm night-glowing entrance glass (M_PAVILION).
func _sdp_entrance(cu: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	_kbox(cu - 1.95, cu + 1.95, 0.12, 1.30, g - 0.4, g + 0.16, SDP_BASE.darkened(0.12))
	_kbox(cu - 1.80, cu - 1.24, -0.02, 0.28, g - 0.3, g + 3.50, SDP_FRAME)
	_kbox(cu + 1.24, cu + 1.80, -0.02, 0.28, g - 0.3, g + 3.50, SDP_FRAME)
	_kbox(cu - 1.86, cu + 1.86, -0.02, 0.32, g + 3.50, g + 3.92, SDP_FRAME)
	kit_face(0.14)
	kit_door(cu, g + 0.16, 3.2, 1.20, SDP_FRAME, PAL_DARK_DOOR)
	# Warm glowing entrance door glass (M_PAVILION) 4 cm proud of the door leaf.
	_mode = M_PAVILION
	_wall(_w(cu - 1.04, 0.23), _w(cu - 0.08, 0.23), g + 0.42, g + 3.12, _b, SDP_ENTRANCE_GLOW)
	_wall(_w(cu + 0.08, 0.23), _w(cu + 1.04, 0.23), g + 0.42, g + 3.12, _b, SDP_ENTRANCE_GLOW)
	kit_face(0.0)
	_mode = keep


## Builds Stary Dom Poselski's low grey hipped roofs over its three wings and rounded west corner,
## kit_dormer rows on the street slopes, three masonry chimney stacks, and the round east drum
## rising to 24.5 m with its flat round cap and cap ledge.
func _sdp_roof_and_drum(ring: PackedVector2Array, drum_ring: PackedVector2Array, wiejska_i: int,
		g: float, block_o: Vector2, axis: Vector2, south: Vector2) -> void:
	_mode = M_STONE
	var eave := g + SDP_EAVE_H
	# Measure main north bar, projecting north/south bays, and east wing directly from `ring`
	# in the current local frame (never hardcoded offsets relative to _centre(ring)).
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	var u_north0 := INF
	var u_north1 := -INF
	var v_north := lo.y + 2.4
	var v_court := lo.y + 17.9
	var nr_u0 := INF
	var nr_u1 := -INF
	var sb_u0 := INF
	var sb_u1 := -INF
	var sb_v1 := -INF
	var u_east0 := INF
	var u_east1 := -INF
	var v_east1 := -INF
	for p in ring:
		var l := _local(p)
		if l.y < lo.y + 1.0:
			nr_u0 = minf(nr_u0, l.x)
			nr_u1 = maxf(nr_u1, l.x)
		elif l.y < lo.y + 3.2:
			u_north0 = minf(u_north0, l.x)
			u_north1 = maxf(u_north1, l.x)
			v_north = minf(v_north, l.y)
		if l.x > nr_u0 - 2.0 and l.x < nr_u1 + 2.0 and l.y > lo.y + 19.0 and l.y < lo.y + 23.0:
			sb_u0 = minf(sb_u0, l.x)
			sb_u1 = maxf(sb_u1, l.x)
			sb_v1 = maxf(sb_v1, l.y)
		if l.x > hi.x - 18.0 and l.y > lo.y + 26.0:
			u_east0 = minf(u_east0, l.x)
			u_east1 = maxf(u_east1, l.x)
			v_east1 = maxf(v_east1, l.y)
	# Second pass for south courtyard projection once nr_u0/nr_u1 are known.
	if sb_u0 == INF:
		for p in ring:
			var l := _local(p)
			if l.x > nr_u0 - 1.0 and l.x < nr_u1 + 1.0 and l.y > v_north + 16.5 and l.y < v_north + 21.0:
				sb_u0 = minf(sb_u0, l.x)
				sb_u1 = maxf(sb_u1, l.x)
				sb_v1 = maxf(sb_v1, l.y)
	# 1. Main north bar hipped roof (rise 2.50 m -> ridge at g + 25.0 m).
	var n_cu := (u_north0 + u_north1) * 0.5
	var n_cv := (v_north + v_court) * 0.5
	var n_hu := (u_north1 - u_north0) * 0.5
	var n_hv := (v_court - v_north) * 0.5
	_hip(n_cu, n_cv, n_hu, n_hv, eave, SDP_ROOF_RISE, SDP_ROOF)
	# Tucked hips over the north central risalit and south courtyard bay, aligned to measured walls.
	if nr_u1 > nr_u0 + 6.0:
		_hip((nr_u0 + nr_u1) * 0.5, (lo.y + n_cv) * 0.5, (nr_u1 - nr_u0) * 0.5, (n_cv - lo.y) * 0.5,
				eave, SDP_ROOF_RISE - 0.08, SDP_ROOF)
	if sb_u1 > sb_u0 + 4.0 and sb_v1 > n_cv + 4.0:
		_hip((sb_u0 + sb_u1) * 0.5, (n_cv + sb_v1) * 0.5, (sb_u1 - sb_u0) * 0.5, (sb_v1 - n_cv) * 0.5,
				eave, SDP_ROOF_RISE - 0.14, SDP_ROOF)
	# 2. East wing hipped roof (tucked 5 cm under main bar ridge).
	var e_cu := (u_east0 + u_east1) * 0.5
	var e_cv := (n_cv + v_east1) * 0.5
	var e_hu := (u_east1 - u_east0) * 0.5
	var e_hv := (v_east1 - n_cv) * 0.5
	_hip(e_cu, e_cv, e_hu, e_hv, eave, SDP_ROOF_RISE - 0.05, SDP_ROOF)
	# 3. West rounded corner conical hip cap joining the north bar and Wiejska wing cleanly.
	var west_c := _w(u_north0 + 0.4, n_cv + 0.2)
	_frustum(_circle(west_c, 7.55, 16), eave, _circle(west_c, 0.50, 16), eave + SDP_ROOF_RISE - 0.16,
			SDP_ROOF, SDP_ROOF.darkened(0.08))
	# 4. East corner round drum (22.0 - 24.5 m) with crisp cream rim and darker flat round cap.
	var drum_c := _centre(drum_ring) if drum_ring.size() >= 3 else _w(e_cu, n_cv)
	var drum_r := 6.05
	if drum_ring.size() >= 3:
		drum_r = 0.0
		for dp in drum_ring:
			drum_r += dp.distance_to(drum_c)
		drum_r /= float(drum_ring.size())
	var drum_poly := _circle(drum_c, drum_r, 16)
	_prism(drum_poly, eave - 0.5, g + SDP_DRUM_TOP, SDP_STONE, SDP_ROOF.darkened(0.22), M_STONE, M_STONE)
	kit_ledge_ring(drum_poly, g + SDP_DRUM_TOP - 0.30, 0.36, SDP_FRAME, 0.20)
	# 5. Dormers (kit_dormer) on the North (Sejm) and East slopes, ~7.8 m apart.
	var d_in := 2.1
	var n_slope_y := eave + SDP_ROOF_RISE * (d_in / maxf(n_hv - 0.15, 1.0))
	if nr_u0 > u_north0 + 10.0:
		for du: float in _spread(u_north0 + 5.5, nr_u0 - 2.0, 3):
			kit_dormer(_w(du, v_north + d_in), -south, n_slope_y, SDP_ROOF.lightened(0.06), SDP_FRAME, SDP_GLASS)
	if u_north1 > nr_u1 + 12.0:
		for du: float in _spread(nr_u1 + 2.5, u_north1 - 7.5, 3):
			kit_dormer(_w(du, v_north + d_in), -south, n_slope_y, SDP_ROOF.lightened(0.06), SDP_FRAME, SDP_GLASS)
	var e_slope_y := eave + (SDP_ROOF_RISE - 0.05) * (d_in / maxf(e_hu - 0.15, 1.0))
	for dv: float in _spread(n_cv + 6.5, v_east1 - 5.5, 2):
		kit_dormer(_w(u_east1 - d_in, dv), axis, e_slope_y, SDP_ROOF.lightened(0.06), SDP_FRAME, SDP_GLASS)
	# 6. Two chimney stacks on the North bar and East wing ridges.
	for ch: Vector2 in [Vector2(lerpf(u_north0, nr_u0, 0.55), n_cv), Vector2(e_cu, lerpf(n_cv, v_east1, 0.6))]:
		_lbox(ch.x, ch.y, 0.65, 0.55, eave + SDP_ROOF_RISE - 0.7, eave + SDP_ROOF_RISE + 1.35, SDP_CHIMNEY)
		_lbox(ch.x, ch.y, 0.78, 0.68, eave + SDP_ROOF_RISE + 1.35, eave + SDP_ROOF_RISE + 1.52, SDP_CHIMNEY.darkened(0.18))
	# 7. West angled Wiejska wing hipped roof, three street-slope dormers, and third chimney stack.
	if wiejska_i >= 0:
		var wa := ring[wiejska_i]
		var wb := ring[(wiejska_i + 1) % ring.size()]
		var wlen := wa.distance_to(wb)
		var w_out := _out(ring, wa, wb)
		var w_dir := (wb - wa) / wlen
		_o = wa
		_a = w_dir
		_b = -w_out  # +v points into the west wing
		var w_depth := 14.5
		_hip(wlen * 0.5, w_depth * 0.5, wlen * 0.5, w_depth * 0.5, eave, SDP_ROOF_RISE - 0.10, SDP_ROOF)
		var w_slope_y := eave + (SDP_ROOF_RISE - 0.10) * (d_in / maxf(w_depth * 0.5 - 0.15, 1.0))
		for du: float in _spread(4.0, wlen - 5.0, 3):
			kit_dormer(_w(du, d_in), w_out, w_slope_y, SDP_ROOF.lightened(0.06), SDP_FRAME, SDP_GLASS)
		_lbox(wlen * 0.45, w_depth * 0.5, 0.65, 0.55, eave + SDP_ROOF_RISE - 0.8, eave + SDP_ROOF_RISE + 1.25, SDP_CHIMNEY)
		_lbox(wlen * 0.45, w_depth * 0.5, 0.78, 0.68, eave + SDP_ROOF_RISE + 1.25, eave + SDP_ROOF_RISE + 1.42, SDP_CHIMNEY.darkened(0.18))
		_o = block_o
		_a = axis
		_b = south


# --- Embassy row 1 on al. Ujazdowskie and Wiejska (docs/landmarks/specs/ujazdowskie_row1.md) ----

## Pałacyk Rembielińskiego (al. Ujazdowskie 6A, 1840s): wide two-storey classical H-plan palace
## (10.9 m) in pale cream with a raised central attic (+1.5 m), four two-storey loggia pilasters
## and entablature on the avenue courtyard front, balustraded parapet, and low grey hipped roofs.
const RB_NAME := "Pałacyk Rembielińskiego"
const RB_WALL := Color("#ddd6c4")           # pale cream classical render
const RB_PLINTH := Color("#b8b1a0")         # base plinth (0 - 1.0 m)
const RB_TRIM := Color("#ece8de")           # white window frames, cornice, pilasters, balustrade
const RB_GLASS := Color("#4a5660")          # window glass
const RB_ROOF := Color("#7a8084")           # low grey hipped roof
const RB_DOOR := Color("#5e432f")           # wooden palace doors
const RB_LAMP := Color("#ffd9a0")           # warm entrance door lights (M_LAMP)
const RB_PLINTH_H := 1.0
const RB_EAVE_H := 10.9
const RB_ATTIC_H := 1.5
const RB_BAL_H := 1.0
const RB_ROOF_RISE := 2.0

## Willa Raua (al. Ujazdowskie 27, 1860s): two-storey Italianate cream villa (7.6 m) with
## rusticated corners (kit_bands), round-arched ground-floor openings and wooden door, pedimented
## first-floor windows, deep bracketed cornice (0.6 m), and low grey hipped roof (2.4 m).
const WR_NAME := "Willa Raua"
const WR_WALL := Color("#e2dccb")           # cream Italianate render
const WR_PLINTH := Color("#bcb5a4")         # plinth (0 - 0.8 m)
const WR_TRIM := Color("#ece8de")           # white frames, cornice, brackets, pediments
const WR_GLASS := Color("#4a5660")          # window glass
const WR_DOOR := Color("#6b4a32")           # round-arched wooden entrance door
const WR_ROOF := Color("#6f767b")           # low grey hipped roof
const WR_LAMP := Color("#ffd9a0")           # warm entrance door light (M_LAMP)
const WR_PLINTH_H := 0.8
const WR_EAVE_H := 7.6
const WR_CORNICE_H := 0.6
const WR_ROOF_RISE := 2.4

## Pałacyk Dziewulskich (al. Ujazdowskie 33/35): compact two-storey white-cream villa (7.6 m)
## with a rounded SE corner bay, plain cornice, 0.8 m parapet hiding a very low grey roof (1.0 m),
## and a small columned porch on the avenue side.
const DZW_NAME := "Pałacyk Dziewulskich"
const DZW_WALL := Color("#e6e1d3")          # white-cream render
const DZW_PLINTH := Color("#c4bfb2")        # plinth (0 - 0.6 m)
const DZW_TRIM := Color("#ece8de")          # plain cornice, coping, white frames
const DZW_GLASS := Color("#4a5660")         # window glass
const DZW_DOOR := Color("#5e432f")          # porch wooden door
const DZW_ROOF := Color("#8a9094")          # very low grey roof behind parapet
const DZW_LAMP := Color("#ffd9a0")          # warm porch door light (M_LAMP)
const DZW_PLINTH_H := 0.6
const DZW_EAVE_H := 7.6
const DZW_PARAPET_H := 0.8
const DZW_ROOF_RISE := 1.0

## Pałac pod Karczochem (al. Ujazdowskie / Wiejska): five-storey cream palatial tenement (17.5 m)
## with glowing ground-floor shops (M_PAVILION), iron balconies on the 1st and 3rd floors, eave
## cornice, flat roof, and a SW corner turret rising 3.0 m with a domed cap and stone artichoke.
const PK_NAME := "Pałac Pod Karczochem"
const PK_WALL := Color("#ddd3bd")           # cream palatial render
const PK_BASE := Color("#cfc4ac")           # ground-floor shopfront render
const PK_TRIM := Color("#ece8de")           # window surrounds, ledges, cornice, balcony slabs
const PK_GLASS := Color("#4a5660")          # upper storey window glass
const PK_SHOP_GLOW := Color("#e8d4a2")      # warm glowing shop glass (M_PAVILION)
const PK_ROOF := Color("#7d8286")           # flat roof membrane behind cornice
const PK_TURRET_CAP := Color("#6c7277")     # domed turret cap
const PK_ARTICHOKE := Color("#e5dec9")      # cream stone artichoke finial
const PK_GROUND_H := 4.0
const PK_EAVE_H := 17.5
const PK_TURRET_RISE := 3.0


## Shared helper for embassy row 1: finds a named OSM landmark outline, offsets it outward by 0.5 m
## for its replacement zone so the map's plain prism is dropped, and stores the raw outline.
func _ur1_find(key: String, osm_name: String) -> void:
	var raw := _landmark(osm_name)
	if raw.size() < 3:
		push_error("%s: landmark outline '%s' is missing from centrum.json" % [key, osm_name])
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site(key, [zone])
	if not sites.is_empty() and sites[-1]["key"] == key:
		sites[-1]["raw"] = raw


## Cleans an outline into straight runs by dropping edges shorter than `min_edge` and near-collinear
## vertices (`dot > col_dot`), then ensures counter-clockwise winding.
func _ur1_clean_ring(raw: PackedVector2Array, min_edge: float, col_dot: float) -> PackedVector2Array:
	var cur := PackedVector2Array(raw)
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < min_edge:
				changed = true
				continue
			if d1.length() > 0.001 and d0.normalized().dot(d1.normalized()) > col_dot:
				changed = true
				continue
			next.append(p)
		cur = next
	if Geometry2D.is_polygon_clockwise(cur):
		cur.reverse()
	return cur if cur.size() >= 3 else raw


## Starts a kit_front along edge a->b oriented so _b matches the outward normal `out`.
func _ur1_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Computes the dominant east-west axis (+u east-ish, +v south-ish) from the longest east-west edge.
func _ur1_axis(ring: PackedVector2Array) -> Vector2:
	var axis := Vector2(1.0, 0.0)
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		if e.length() > longest and absf(e.x) >= absf(e.y):
			longest = e.length()
			axis = e.normalized()
	if axis.x < 0.0:
		axis = -axis
	return axis


## Finds Pałacyk Rembielińskiego's OSM outline and registers the `rembielinskiego` site.
func _find_rembielinskiego() -> void:
	_ur1_find("rembielinskiego", RB_NAME)


## Builds Pałacyk Rembielińskiego: pale cream H-plan classical palace (10.9 m) with plinth,
## string course, eave cornice ring, raised central attic (+1.5 m), four-pilaster entrance loggia
## with steps and entablature on the avenue face, balustraded parapet, low grey hipped roofs,
## and full outline collision.
func _build_rembielinskiego(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur1_clean_ring(raw, 0.75, 0.990)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur1_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	# Measure H-plan wings and recessed courtyard bounds directly from ring edges.
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Identify the recessed West avenue courtyard front (longest edge facing -axis, ~25 m long).
	var ave_i := -1
	var ave_len := 0.0
	var west_mid_u := (lo.x + hi.x) * 0.5 - 8.5
	var mid_v := (lo.y + hi.y) * 0.5
	var east_mid_u := (lo.x + hi.x) * 0.5 + 8.5
	var north_in_v := lo.y + 8.5
	var south_in_v := hi.y - 8.5
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		if out.dot(-axis) > 0.85 and ln > 14.0 and ln > ave_len:
			ave_len = ln
			ave_i = i
			west_mid_u = ml.x
			mid_v = ml.y
		elif out.dot(axis) > 0.85 and ln >= 4.5 and ml.x > (lo.x + hi.x) * 0.5 and ml.x < hi.x - 4.0:
			east_mid_u = ml.x
		elif out.dot(south) > 0.85 and ln >= 6.0 and ml.y < mid_v - 4.0:
			north_in_v = ml.y
		elif out.dot(-south) > 0.85 and ln >= 6.0 and ml.y > mid_v + 4.0:
			south_in_v = ml.y
	# Main two-storey classical body, dark attic floor cap, plinth, string course, and eave cornice.
	_prism(ring, g - 0.5, g + RB_EAVE_H, RB_WALL, none, M_STONE)
	_cap(ring, g + RB_EAVE_H - 0.05, RB_ROOF.darkened(0.20))
	kit_ledge_ring(ring, g - 0.4, RB_PLINTH_H + 0.4, RB_PLINTH, 0.12)
	kit_ledge_ring(ring, g + 5.35, 0.24, RB_TRIM, 0.10)
	kit_cornice_ring(ring, g + RB_EAVE_H - 0.45, RB_TRIM, 0.45, 0.48)
	# Dress every straight facade of the H-plan palace.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.8:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "side"
		if i == ave_i:
			kind = "avenue"
		elif out.dot(-axis) > 0.85 and ml.x < lo.x + 2.5:
			kind = "west_wing"
		elif out.dot(south) > 0.85 and ml.y > hi.y - 3.0:
			kind = "south_front"
		elif out.dot(-south) > 0.85 and ml.y < lo.y + 3.0:
			kind = "north_front"
		elif out.dot(axis) > 0.55 and absf(ml.y - mid_v) < 7.5 and ml.x > east_mid_u + 1.0:
			kind = "bow"
		_rb_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	# Raised central attic (+1.5 m) over the middle third and low grey hipped roofs (2.0 m rise).
	_rb_attic_and_roof(g, lo, hi, west_mid_u, east_mid_u, mid_v, north_in_v, south_in_v)
	_collide(raw)
	_mode = M_STONE


## Dresses one straight facade of Pałacyk Rembielińskiego: the recessed avenue front gets the
## four-pilaster two-storey entrance loggia, steps, tall arched ground-floor openings and attic
## balustrade; front wings and Piękna face get kit_window rows and parapet balustrade; secondary
## faces use kit_panes with sill ledges to stay comfortably under 2,800 triangles.
func _rb_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur1_front_edge(a, b, out)
	var sy0 := g + 1.40
	var sy1 := g + 6.25
	var h0 := 2.85
	var h1 := 2.25
	match kind:
		"avenue":
			var cu := w * 0.5
			var mid_hw := minf(6.6, w * 0.30)
			# Entrance loggia: four two-storey kit_pilaster columns, projecting entablature, steps.
			_rb_loggia(cu, mid_hw, g)
			# Flanking bays outside the loggia on the recessed avenue wall.
			for side: float in [-1.0, 1.0]:
				var u_in := cu + side * (mid_hw + 0.5)
				var u_out := w - 1.1 if side > 0.0 else 1.1
				var span := absf(u_out - u_in)
				if span >= 2.2:
					var b_lo := minf(u_in, u_out)
					var b_hi := maxf(u_in, u_out)
					var n_fl := clampi(roundi(span / 3.0), 1, 2)
					kit_window_grid(b_lo, b_hi, n_fl, [sy0, sy1], [h0, h1], Win.SILL, RB_TRIM, RB_GLASS, 0.60)
			# Balustraded parapet on the flanking segments outside the raised middle attic.
			if cu - mid_hw > 1.2:
				kit_attic(0.2, cu - mid_hw - 0.1, g + RB_EAVE_H, RB_TRIM, RB_BAL_H, Attic.BALUSTRADE)
			if w - (cu + mid_hw) > 1.2:
				kit_attic(cu + mid_hw + 0.1, w - 0.2, g + RB_EAVE_H, RB_TRIM, RB_BAL_H, Attic.BALUSTRADE)
		"west_wing":
			var bays := clampi(roundi((w - 1.4) / 3.0), 2, 3)
			kit_window_grid(0.9, w - 0.9, bays, [sy0, sy1], [h0, h1], Win.SILL, RB_TRIM, RB_GLASS, 0.60)
			kit_attic(0.2, w - 0.2, g + RB_EAVE_H, RB_TRIM, RB_BAL_H, Attic.BALUSTRADE)
		"south_front":
			var bays := maxi(2, roundi((w - 1.4) / 3.0))
			var cols := _spread(0.9, w - 0.9, bays)
			kit_ledge(0.4, w - 0.4, sy0 - 0.18, 0.14, RB_TRIM, 0.10)
			kit_ledge(0.4, w - 0.4, sy1 - 0.18, 0.14, RB_TRIM, 0.10)
			kit_panes(cols, [sy0], 1.20, h0, RB_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.20, h1, RB_GLASS, 0.06)
			kit_attic(0.2, w - 0.2, g + RB_EAVE_H, RB_TRIM, RB_BAL_H, Attic.BALUSTRADE)
		"north_front":
			var bays := maxi(2, roundi((w - 1.4) / 3.1))
			var cols := _spread(0.9, w - 0.9, bays)
			kit_panes(cols, [sy0], 1.20, h0, RB_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.20, h1, RB_GLASS, 0.06)
		"bow":
			var cols := [w * 0.5]
			kit_panes(cols, [sy0], 1.15, h0, RB_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.15, h1, RB_GLASS, 0.06)
		_:
			var bays := maxi(1, roundi((w - 1.4) / 3.2))
			var cols := _spread(0.8, w - 0.8, bays)
			kit_panes(cols, [sy0], 1.15, h0, RB_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.15, h1, RB_GLASS, 0.06)


## Builds Pałacyk Rembielińskiego's avenue entrance loggia: wide classical steps, shadowed recess
## behind four bold two-storey kit_pilaster columns, projecting mid-storey balcony with rail, deep
## upper entablature, arched wooden door with warm night lights (M_LAMP), and tall arched openings.
func _rb_loggia(cu: float, mid_hw: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	# Three broad classical entrance steps rising cleanly outside the 0.12 m plinth lip.
	for k in 3:
		var step_d := 2.8 - float(k) * 0.65
		var y0 := g - 0.3 if k == 0 else g + float(k) * 0.30
		_kbox(cu - mid_hw - 0.4, cu + mid_hw + 0.4, 0.16, 0.16 + step_d, y0, g + float(k + 1) * 0.30, RB_PLINTH.lightened(0.04))
	# Recessed dark-cream loggia backing (thin slab proud of wall, clear of plinth and string course).
	_kbox(cu - mid_hw + 0.1, cu + mid_hw - 0.1, 0.01, 0.04, g + RB_PLINTH_H + 0.06, g + 5.28, RB_WALL.darkened(0.18))
	_kbox(cu - mid_hw + 0.1, cu + mid_hw - 0.1, 0.01, 0.04, g + 5.64, g + 10.08, RB_WALL.darkened(0.18))
	# Four bold two-storey-tall kit_pilaster columns standing proud of the loggia face.
	kit_face(0.16)
	var col_us := [cu - mid_hw + 0.45, cu - mid_hw * 0.34, cu + mid_hw * 0.34, cu + mid_hw - 0.45]
	for pu: float in col_us:
		kit_pilaster(pu, g + RB_PLINTH_H + 0.06, g + 10.12, RB_TRIM, 0.72, 0.62)
	kit_face(0.0)
	# Projecting mid-storey loggia balcony slab + parapet rail, clear of the 0.10 m string course.
	_kbox(cu - mid_hw - 0.2, cu + mid_hw + 0.2, 0.16, 1.24, g + 5.20, g + 5.52, RB_TRIM)
	_kbox(cu - mid_hw - 0.15, cu + mid_hw + 0.15, 0.98, 1.18, g + 5.52, g + 6.14, RB_TRIM.darkened(0.08))
	_kbox(cu - mid_hw - 0.18, cu + mid_hw + 0.18, 0.94, 1.22, g + 6.14, g + 6.28, RB_TRIM)
	# Deep upper entablature crowning the four columns, tucked cleanly under the 10.9 m cornice top.
	_kbox(cu - mid_hw - 0.35, cu + mid_hw + 0.35, 0.18, 1.22, g + 10.12, g + 10.68, RB_TRIM)
	# Central arched wooden entrance door flanked by two tall arched ground-floor openings.
	kit_face(0.08)
	kit_door(cu, g + RB_PLINTH_H + 0.06, 3.30, 1.05, RB_TRIM, RB_DOOR, true)
	for s: float in [-1.0, 1.0]:
		var bu := cu + s * mid_hw * 0.66
		kit_window(bu, g + 1.45, 2.70, Win.ARCHED, RB_TRIM, RB_GLASS, 0.62)
		# Small warm door lamps flanking the central palace portal (glow at night).
		_lbox(cu + s * 1.45, 0.22, 0.12, 0.10, g + 2.85, g + 3.20, RB_LAMP, M_LAMP, RB_LAMP)
	# Three arched first-floor windows between the four pilasters.
	for bu: float in [cu - mid_hw * 0.66, cu, cu + mid_hw * 0.66]:
		kit_window(bu, g + 6.38, 2.12, Win.ARCHED, RB_TRIM, RB_GLASS, 0.62)
	kit_face(0.0)
	_mode = keep


## Builds Pałacyk Rembielińskiego's raised central attic (+1.5 m over the middle third) with its
## cornice, pilasters and balustrade, plus low grey hipped roofs (2.0 m rise) over the north bar,
## south bar, central spine, and east garden bow.
func _rb_attic_and_roof(g: float, lo: Vector2, hi: Vector2, west_mid_u: float, east_mid_u: float,
		mid_v: float, north_in_v: float, south_in_v: float) -> void:
	_mode = M_STONE
	var eave := g + RB_EAVE_H
	var attic_top := eave + RB_ATTIC_H
	# Raised middle third attic box (10.9 - 12.4 m), aligned to the measured avenue front centre `mid_v`.
	var au0 := west_mid_u + 0.08
	var au1 := east_mid_u - 0.08
	var av0 := mid_v - 6.8
	var av1 := mid_v + 6.8
	var attic_ring := _urect(au0, au1, av0, av1)
	_prism(attic_ring, eave - 0.05, attic_top, RB_WALL, RB_ROOF.darkened(0.14), M_STONE, M_STONE)
	kit_cornice_ring(attic_ring, attic_top - 0.35, RB_TRIM, 0.35, 0.35)
	# Classical pilasters and balustrade crowning the raised central attic on the avenue (west) face.
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	var aw := _ur1_front_edge(_w(au0, av1), _w(au0, av0), -keep_a)
	for pu: float in [0.55, aw * 0.35, aw * 0.65, aw - 0.55]:
		kit_pilaster(pu, eave + 0.05, attic_top - 0.35, RB_TRIM, 0.55, 0.14)
	kit_attic(0.2, aw - 0.2, attic_top, RB_TRIM, 0.85, Attic.BALUSTRADE)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	# Low hipped roof over the raised middle attic, plus north bar, south bar, and central spine.
	_hip((au0 + au1) * 0.5, mid_v, (au1 - au0) * 0.5 - 0.3, 6.4, attic_top, 1.4, RB_ROOF)
	_hip((lo.x + hi.x) * 0.5, (lo.y + north_in_v) * 0.5, (hi.x - lo.x) * 0.5 - 0.4,
			(north_in_v - lo.y) * 0.5 - 0.4, eave, RB_ROOF_RISE, RB_ROOF)
	_hip((lo.x + hi.x) * 0.5, (south_in_v + hi.y) * 0.5, (hi.x - lo.x) * 0.5 - 0.4,
			(hi.y - south_in_v) * 0.5 - 0.4, eave, RB_ROOF_RISE, RB_ROOF)
	_hip((west_mid_u + east_mid_u) * 0.5, (north_in_v + south_in_v) * 0.5,
			(east_mid_u - west_mid_u) * 0.5 - 0.25, (south_in_v - north_in_v) * 0.5 + 3.2,
			eave, RB_ROOF_RISE - 0.12, RB_ROOF)
	# Conical grey roof cap fitted strictly inside the east garden bow parapet.
	var bow_c := _w(east_mid_u + 0.45, mid_v)
	_frustum(_circle(bow_c, 5.85, 10), eave, _circle(bow_c, 0.55, 10), eave + RB_ROOF_RISE - 0.22,
			RB_ROOF, RB_ROOF.darkened(0.08))


## Finds Willa Raua's OSM outline and registers the `willa_raua` site.
func _find_willa_raua() -> void:
	_ur1_find("willa_raua", WR_NAME)


## Builds Willa Raua: two-storey Italianate cream villa (7.6 m) with plinth, string course,
## rusticated corners (kit_bands), round-arched ground-floor openings and wooden entrance door,
## pedimented first-floor windows, deep 0.6 m bracketed cornice, low grey hipped roof (2.4 m),
## and full outline collision.
func _build_willa_raua(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur1_clean_ring(raw, 0.55, 0.992)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur1_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Two-storey Italianate cream body, attic floor cap, plinth, string course, and deep 0.6 m cornice.
	_prism(ring, g - 0.5, g + WR_EAVE_H, WR_WALL, none, M_STONE)
	_cap(ring, g + WR_EAVE_H - 0.05, WR_ROOF.darkened(0.18))
	kit_ledge_ring(ring, g - 0.4, WR_PLINTH_H + 0.4, WR_PLINTH, 0.12)
	kit_ledge_ring(ring, g + 4.10, 0.22, WR_TRIM, 0.10)
	kit_cornice_ring(ring, g + WR_EAVE_H - WR_CORNICE_H, WR_TRIM, WR_CORNICE_H, 0.65)
	# Identify main Piękna (south) face and dress every straight face.
	var south_i := _edge_facing(ring, south, 15.0)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.8:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "west"
		if i == south_i:
			kind = "south"
		elif out.dot(axis) > 0.85 and ml.x > hi.x - 1.5:
			kind = "east_wing"
		elif out.dot(axis) > 0.85:
			kind = "east_recess"
		elif out.dot(-south) > 0.85:
			kind = "north"
		_wr_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	# Low grey hipped roof (2.4 m rise) over the main block, north wing, and east projections.
	_wr_roof(ring, g, lo, hi)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Willa Raua: rusticated corner strips (kit_bands), round-arched ground-floor
## windows and wooden entrance door (on Piękna), pedimented first-floor windows, and brackets under
## the deep 0.6 m cornice on street faces.
func _wr_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur1_front_edge(a, b, out)
	var fa := _o
	var fdir := _a
	var fout := _b
	var sy0 := g + 1.15
	var sp0 := g + 2.65
	var sy1 := g + 4.55
	var h1 := 1.90
	# Bracketed cornice corbels under the 0.6 m deep cornice on visible street faces.
	if kind in ["south", "east_wing", "east_recess"] or (kind == "north" and w >= 6.0):
		_wr_brackets(w, g + WR_EAVE_H - WR_CORNICE_H)
	# Rusticated corners via kit_bands at both ends of the street-facing corner fronts.
	if kind in ["south", "east_wing"] and w >= 5.5:
		kit_bands(0.08, 1.30, g + WR_PLINTH_H + 0.05, g + WR_EAVE_H - WR_CORNICE_H - 0.15, 1.10, WR_WALL.darkened(0.10))
		kit_bands(w - 1.30, w - 0.08, g + WR_PLINTH_H + 0.05, g + WR_EAVE_H - WR_CORNICE_H - 0.15, 1.10, WR_WALL.darkened(0.10))
	match kind:
		"south":
			# Five bays matching Street View: two tall arched windows each side of the pedimented portal.
			var bays := 5
			var cols := _spread(1.8, w - 1.8, bays)
			var mid := bays / 2
			var cu: float = cols[mid]
			# Round-arched wooden door framed by pilasters, triangular pediment, step, and warm lamp.
			_kbox(cu - 1.5, cu + 1.5, 0.14, 1.10, g - 0.3, g + 0.30, WR_PLINTH.lightened(0.04))
			kit_pilaster(cu - 1.25, g + 0.30, g + 3.65, WR_TRIM, 0.38, 0.24)
			kit_pilaster(cu + 1.25, g + 0.30, g + 3.65, WR_TRIM, 0.38, 0.24)
			kit_door(cu, g + 0.30, 3.05, 0.90, WR_TRIM, WR_DOOR, true)
			kit_pediment(cu, 1.55, g + 3.65, 0.72, WR_TRIM, WR_ROOF, 0.35)
			_lbox(cu + 1.52, 0.14, 0.10, 0.08, g + 2.55, g + 2.85, WR_LAMP, M_LAMP, WR_LAMP)
			for k in bays:
				var bu: float = cols[k]
				if k != mid:
					kit_round_window(fa + fdir * bu, fdir, fout, sy0, sp0, 0.56, WR_TRIM, WR_GLASS)
				kit_window(bu, sy1, h1, Win.PEDIMENT, WR_TRIM, WR_GLASS, 0.58)
		"east_wing":
			var cols := _spread(1.4, w - 1.4, 2)
			for bu: float in cols:
				kit_round_window(fa + fdir * bu, fdir, fout, sy0, sp0, 0.56, WR_TRIM, WR_GLASS)
				kit_window(bu, sy1, h1, Win.PEDIMENT, WR_TRIM, WR_GLASS, 0.58)
		"east_recess":
			var bays := maxi(1, roundi((w - 1.6) / 3.0))
			var cols := _spread(1.2 if w >= 5.5 else w * 0.5, w - 1.2 if w >= 5.5 else w * 0.5, bays)
			for bu: float in cols:
				kit_round_window(fa + fdir * bu, fdir, fout, sy0, sp0, 0.54, WR_TRIM, WR_GLASS)
			kit_ledge(0.6, w - 0.6, sy1 - 0.18, 0.14, WR_TRIM, 0.10)
			kit_panes(cols, [sy1], 1.16, h1, WR_GLASS, 0.06)
		"north":
			var bays := maxi(1, roundi((w - 1.6) / 3.4))
			var cols := _spread(1.1 if w >= 5.0 else w * 0.5, w - 1.1 if w >= 5.0 else w * 0.5, bays)
			if w >= 11.0:
				for bu: float in cols:
					kit_round_window(fa + fdir * bu, fdir, fout, sy0, sp0, 0.54, WR_TRIM, WR_GLASS)
			else:
				kit_ledge(0.5, w - 0.5, sy0 - 0.18, 0.14, WR_TRIM, 0.10)
				kit_panes(cols, [sy0], 1.12, 1.95, WR_GLASS, 0.06)
			kit_ledge(0.5, w - 0.5, sy1 - 0.18, 0.14, WR_TRIM, 0.10)
			kit_panes(cols, [sy1], 1.12, h1, WR_GLASS, 0.06)
		_:
			var bays := maxi(1, roundi((w - 1.8) / 3.2))
			var cols := _spread(1.0, w - 1.0, bays)
			kit_ledge(0.6, w - 0.6, sy0 - 0.18, 0.14, WR_TRIM, 0.10)
			kit_ledge(0.6, w - 0.6, sy1 - 0.18, 0.14, WR_TRIM, 0.10)
			kit_panes(cols, [sy0, sy1], 1.15, 1.95, WR_GLASS, 0.06)


## Places regularly spaced stone corbel brackets under Willa Raua's deep 0.6 m overhanging cornice.
func _wr_brackets(w: float, cornice_y: float) -> void:
	var n := maxi(2, roundi((w - 0.6) / 2.2))
	for bu: float in _spread(0.45, w - 0.45, n):
		_kbox(bu - 0.10, bu + 0.10, 0.02, 0.56, cornice_y - 0.42, cornice_y, WR_TRIM.darkened(0.08))


## Builds Willa Raua's low grey hipped roof (2.4 m rise) over the main block, north wing, and east
## corner wings, tucked cleanly with slight ridge offsets so intersecting slopes never z-fight.
func _wr_roof(ring: PackedVector2Array, g: float, lo: Vector2, hi: Vector2) -> void:
	_mode = M_STONE
	var eave := g + WR_EAVE_H
	var nw_u0 := -4.3
	var nw_u1 := 7.8
	var main_v0 := -6.3
	var east_in_u := 8.7
	var rec_v0 := 0.45
	var rec_v1 := 10.25
	for p in ring:
		var l := _local(p)
		if l.y < lo.y + 1.5:
			nw_u0 = minf(nw_u0, l.x)
			nw_u1 = maxf(nw_u1, l.x)
		if l.x < lo.x + 2.0 and l.y < 0.0:
			main_v0 = minf(main_v0, l.y)
	# 1. Main villa body hipped roof (2.40 m rise).
	var m_cu := (lo.x + east_in_u) * 0.5
	var m_cv := (main_v0 + hi.y) * 0.5
	_hip(m_cu, m_cv, (east_in_u - lo.x) * 0.5 + 0.25, (hi.y - main_v0) * 0.5 + 0.25, eave, WR_ROOF_RISE, WR_ROOF)
	# 2. North wing hipped roof tucked 0.08 m under the main ridge.
	_hip((nw_u0 + nw_u1) * 0.5, (lo.y + main_v0 + 4.0) * 0.5, (nw_u1 - nw_u0) * 0.5 + 0.20,
			(main_v0 + 4.0 - lo.y) * 0.5 + 0.20, eave, WR_ROOF_RISE - 0.08, WR_ROOF)
	# 3. East projecting wings (NE and SE pavilions) tucked 0.16 m under the main ridge.
	_hip((east_in_u - 2.5 + hi.x) * 0.5, (main_v0 + rec_v0) * 0.5, (hi.x - (east_in_u - 2.5)) * 0.5 + 0.20,
			(rec_v0 - main_v0) * 0.5 + 0.20, eave, WR_ROOF_RISE - 0.16, WR_ROOF)
	_hip((east_in_u - 2.5 + hi.x) * 0.5, (rec_v1 + hi.y) * 0.5, (hi.x - (east_in_u - 2.5)) * 0.5 + 0.20,
			(hi.y - rec_v1) * 0.5 + 0.20, eave, WR_ROOF_RISE - 0.16, WR_ROOF)
	# Two modest chimney stacks straddling the main ridge (seen in 3D Tiles top view).
	for cv: float in [m_cv - 4.0, m_cv + 4.0]:
		_lbox(m_cu, cv, 0.45, 0.40, eave + WR_ROOF_RISE - 0.6, eave + WR_ROOF_RISE + 0.85, WR_WALL.darkened(0.14))


## Finds Pałacyk Dziewulskich's OSM outline and registers the `dziewulskich` site.
func _find_dziewulskich() -> void:
	_ur1_find("dziewulskich", DZW_NAME)


## Builds Pałacyk Dziewulskich: compact two-storey white-cream villa (7.6 m) on its rounded-corner
## outline with plinth, string course, plain cornice ring, 0.8 m perimeter parapet hiding a very low
## grey roof (1.0 m rise), small columned porch on the avenue side, and full outline collision.
func _build_dziewulskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	# Simplify with Douglas-Peucker so both the true SW corner and the curved SE bay stay intact.
	var ring := _simplify(raw, 0.35)
	if Geometry2D.is_polygon_clockwise(ring):
		ring.reverse()
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur1_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Two-storey white-cream body, dark roof deck, plinth, string course, plain cornice, 0.8 m parapet.
	_prism(ring, g - 0.5, g + DZW_EAVE_H, DZW_WALL, none, M_STONE)
	_cap(ring, g + DZW_EAVE_H - 0.05, DZW_ROOF.darkened(0.15))
	kit_ledge_ring(ring, g - 0.4, DZW_PLINTH_H + 0.4, DZW_PLINTH, 0.10)
	kit_ledge_ring(ring, g + 4.05, 0.20, DZW_TRIM, 0.08)
	kit_cornice_ring(ring, g + DZW_EAVE_H - 0.38, DZW_TRIM, 0.38, 0.34)
	# Perimeter parapet (0.8 m tall, 7.6 - 8.4 m) with inner face and pale coping lip.
	var par_top := g + DZW_EAVE_H + DZW_PARAPET_H
	_prism(ring, g + DZW_EAVE_H, par_top, DZW_WALL, none, M_STONE)
	var inner := _largest(Geometry2D.offset_polygon(ring, -0.32, Geometry2D.JOIN_MITER))
	if inner.size() >= 3:
		var rev := PackedVector2Array(inner)
		rev.reverse()
		_prism(rev, g + DZW_EAVE_H + 0.02, par_top, DZW_WALL.darkened(0.12), none, M_STONE)
	kit_ledge_ring(ring, par_top - 0.14, 0.14, DZW_TRIM, 0.08)
	# Identify the East avenue front (longest edge facing +axis).
	var east_i := -1
	var east_len := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		var out := _out(ring, a, b)
		if out.dot(axis) > 0.85 and ln > east_len:
			east_len = ln
			east_i = i
	# Dress every face: avenue porch face, rounded SE corner bay, north driveway bay, and garden walls.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 0.75:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "side"
		if i == east_i:
			kind = "avenue"
		elif ml.x > hi.x - 5.5 and ml.y > hi.y - 8.0 and ln < 2.2:
			kind = "bay"
		elif out.dot(-south) > 0.85 and ml.y < lo.y + 1.5:
			kind = "north_bay"
		elif out.dot(south) > 0.85 and ln > 5.0:
			kind = "south"
		_dz_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	# Very low grey roof (1.0 m rise) measured directly from `ring` and tucked inside the parapet.
	_dz_roof(ring, g, lo, hi)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Pałacyk Dziewulskich: the East avenue face gets the small columned porch
## with warm door light and framed windows; the north bay and south garden face get kit windows;
## curved SE bay and side walls use kit_panes to stay comfortably under the 1,600-triangle budget.
func _dz_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur1_front_edge(a, b, out)
	var sy0 := g + 1.15
	var sy1 := g + 4.50
	var h0 := 2.15
	var h1 := 1.95
	match kind:
		"avenue":
			var cu := w * 0.5
			_dz_porch(cu, g)
			if w >= 6.5:
				for bu: float in [1.15, w - 1.15]:
					kit_window(bu, sy0, h0, Win.SILL_HEAD, DZW_TRIM, DZW_GLASS, 0.54)
			var cols := _spread(1.15, w - 1.15, 3)
			for bu: float in cols:
				kit_window(bu, sy1, h1, Win.SILL_HEAD, DZW_TRIM, DZW_GLASS, 0.54)
		"north_bay":
			var bays := clampi(roundi((w - 1.6) / 3.0), 2, 3)
			kit_window_grid(1.1, w - 1.1, bays, [sy0, sy1], [h0, h1], Win.SILL_HEAD, DZW_TRIM, DZW_GLASS, 0.56)
		"bay":
			# Curved SE corner bay: slim pane on facets wide enough to hold one cleanly.
			if w >= 0.70:
				var pw := clampf(w * 0.62, 0.42, 0.85)
				kit_panes([w * 0.5], [sy0], pw, h0, DZW_GLASS, 0.06)
				kit_panes([w * 0.5], [sy1], pw, h1, DZW_GLASS, 0.06)
		"south":
			var bays := maxi(2, roundi((w - 1.8) / 3.1))
			var cols := _spread(1.1, w - 1.1, bays)
			kit_ledge(0.5, w - 0.5, sy0 - 0.18, 0.14, DZW_TRIM, 0.09)
			kit_ledge(0.5, w - 0.5, sy1 - 0.18, 0.14, DZW_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.16, h0, DZW_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.16, h1, DZW_GLASS, 0.06)
		_:
			if w < 2.6:
				return
			var bays := maxi(1, roundi((w - 1.6) / 3.2))
			var cols := _spread(0.9, w - 0.9, bays)
			kit_ledge(0.4, w - 0.4, sy0 - 0.18, 0.14, DZW_TRIM, 0.09)
			kit_ledge(0.4, w - 0.4, sy1 - 0.18, 0.14, DZW_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.15, h0, DZW_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.15, h1, DZW_GLASS, 0.06)


## Builds Pałacyk Dziewulskich's small classical porch on the avenue side: stepped base, two
## Tuscan kit_column posts supporting a flat porch entablature and coping, wooden entrance door,
## and a warm porch lamp (M_LAMP).
func _dz_porch(cu: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var hw := 1.75
	var depth := 1.95
	# Two-step porch platform.
	_kbox(cu - hw - 0.25, cu + hw + 0.25, 0.10, depth + 0.45, g - 0.3, g + 0.25, DZW_PLINTH)
	_kbox(cu - hw, cu + hw, 0.10, depth, g + 0.25, g + DZW_PLINTH_H, DZW_PLINTH.lightened(0.05))
	# Two Tuscan columns carrying the porch entablature.
	kit_colonnade(cu - hw + 0.32, cu + hw - 0.32, 2, depth - 0.30, g + DZW_PLINTH_H, g + 3.85, DZW_TRIM, 0.20, Order.TUSCAN)
	_kbox(cu - hw - 0.08, cu + hw + 0.08, -0.04, depth + 0.08, g + 3.85, g + 4.22, DZW_TRIM)
	_kbox(cu - hw - 0.14, cu + hw + 0.14, -0.04, depth + 0.14, g + 4.22, g + 4.38, DZW_TRIM.lightened(0.04))
	# Main wooden door and warm night light inside the porch.
	kit_door(cu, g + DZW_PLINTH_H, 2.75, 0.78, DZW_TRIM, DZW_DOOR, false)
	_lbox(cu, 0.12, 0.12, 0.08, g + 3.45, g + 3.70, DZW_LAMP, M_LAMP, DZW_LAMP)
	_mode = keep


## Builds Pałacyk Dziewulskich's very low grey hipped roof (1.0 m rise) measured directly from
## `ring` in the active local frame so every slope sits cleanly inside the 0.8 m parapet.
func _dz_roof(ring: PackedVector2Array, g: float, lo: Vector2, hi: Vector2) -> void:
	_mode = M_STONE
	var base_y := g + DZW_EAVE_H - 0.02
	# Measure main block, north bay, west annex, and SE rounded bay directly from `ring`.
	var main_u0 := INF
	var main_u1 := -INF
	var main_v0 := INF
	var main_v1 := hi.y - 0.45
	var nb_u0 := INF
	var nb_u1 := -INF
	var ww_v1 := -INF
	for p in ring:
		var l := _local(p)
		if l.y < lo.y + 1.0:
			nb_u0 = minf(nb_u0, l.x)
			nb_u1 = maxf(nb_u1, l.x)
		elif l.y < lo.y + 4.5 and l.x < lo.x + 25.0:
			main_v0 = minf(main_v0, l.y)
		if l.y > hi.y - 6.0 and l.x < lo.x + 12.0:
			main_u0 = minf(main_u0, l.x)
		if l.x < lo.x + 1.5:
			ww_v1 = maxf(ww_v1, l.y)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(_a) > 0.85 and a.distance_to(b) > 6.0:
			main_u1 = _local((a + b) * 0.5).x
	if main_u0 == INF:
		main_u0 = lo.x + 7.5
	if main_u1 == -INF:
		main_u1 = hi.x - 4.5
	if main_v0 == INF:
		main_v0 = lo.y + 3.5
	if ww_v1 == -INF:
		ww_v1 = main_v0 + 6.5
	var pad := 0.45
	# 1. Main villa body low hipped roof tucked inside the parapet.
	var m_u0 := main_u0 + pad
	var m_u1 := main_u1 - pad
	var m_v0 := main_v0 + pad
	var m_v1 := main_v1 - pad
	var m_cu := (m_u0 + m_u1) * 0.5
	var m_cv := (m_v0 + m_v1) * 0.5
	if m_u1 > m_u0 + 2.0 and m_v1 > m_v0 + 2.0:
		_hip(m_cu, m_cv, (m_u1 - m_u0) * 0.5, (m_v1 - m_v0) * 0.5, base_y, DZW_ROOF_RISE, DZW_ROOF)
	# 2. North projecting entrance bay low hip roof (tucked 0.08 m lower).
	if nb_u1 > nb_u0 + 3.0:
		var nu0 := nb_u0 + pad
		var nu1 := nb_u1 - pad
		var nv0 := lo.y + pad
		var nv1 := m_v0 + 2.0
		_hip((nu0 + nu1) * 0.5, (nv0 + nv1) * 0.5, (nu1 - nu0) * 0.5, (nv1 - nv0) * 0.5,
				base_y, DZW_ROOF_RISE - 0.08, DZW_ROOF)
	# 3. West annex low hip roof (tucked 0.12 m lower).
	if m_u0 > lo.x + 2.5 and ww_v1 > main_v0 + 2.0:
		var wu0 := lo.x + pad
		var wu1 := m_u0 + 2.0
		var wv0 := main_v0 + pad
		var wv1 := ww_v1 - pad
		_hip((wu0 + wu1) * 0.5, (wv0 + wv1) * 0.5, (wu1 - wu0) * 0.5, (wv1 - wv0) * 0.5,
				base_y, DZW_ROOF_RISE - 0.12, DZW_ROOF)
	# 4. SE rounded pavilion low conical cap tucked inside the rounded parapet.
	var bay_c := _w(main_u1 + 0.5, hi.y - 3.6)
	_frustum(_circle(bay_c, 2.8, 10), base_y, _circle(bay_c, 0.45, 10),
			base_y + DZW_ROOF_RISE - 0.16, DZW_ROOF, DZW_ROOF.darkened(0.08))
	# Two low masonry chimneys along the main ridge (seen in 3D Tiles top view).
	for ch_u: float in [lerpf(m_u0, m_u1, 0.35), lerpf(m_u0, m_u1, 0.68)]:
		_lbox(ch_u, m_cv, 0.40, 0.35, base_y + DZW_ROOF_RISE - 0.35, base_y + DZW_ROOF_RISE + 0.55, DZW_WALL.darkened(0.14))


## Finds Pałac Pod Karczochem's OSM outline and registers the `pod_karczochem` site.
func _find_pod_karczochem() -> void:
	_ur1_find("pod_karczochem", PK_NAME)


## Builds Pałac pod Karczochem: five-storey cream palatial tenement (17.5 m) with glowing street
## shopfronts (M_PAVILION), window surrounds, iron balconies on the 1st and 3rd floors, crowning
## cornice and flat roof, SW corner turret (+3.0 m) with domed cap and stone artichoke finial
## (1.2 m), and full outline collision.
func _build_pod_karczochem(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur1_clean_ring(raw, 1.15, 0.985)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur1_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Ground floor (0 - 4.0 m) and four upper storeys (4.0 - 17.5 m) with flat roof behind cornice.
	_prism(ring, g - 0.5, g + PK_GROUND_H, PK_BASE, none, M_STONE)
	_prism(ring, g + PK_GROUND_H, g + PK_EAVE_H, PK_WALL, PK_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(ring, g - 0.4, 0.85, PK_BASE.darkened(0.14), 0.10)
	kit_ledge_ring(ring, g + PK_GROUND_H - 0.12, 0.28, PK_TRIM, 0.14)
	kit_cornice_ring(ring, g + PK_EAVE_H - 0.50, PK_TRIM, 0.50, 0.54)
	# Low roof parapet behind the cornice so the flat roof sits recessed.
	_prism(ring, g + PK_EAVE_H, g + PK_EAVE_H + 0.55, PK_WALL, none, M_STONE)
	kit_ledge_ring(ring, g + PK_EAVE_H + 0.43, 0.12, PK_TRIM, 0.08)
	# Locate the chamfered SW street corner edge (facing roughly (-axis + south)).
	var sw_dir := (-axis + south).normalized()
	var corner_i := _edge_facing(ring, sw_dir, 3.5)
	var turret_c := _w(lo.x + 2.8, hi.y - 2.8)
	if corner_i >= 0:
		var ca := ring[corner_i]
		var cb := ring[(corner_i + 1) % ring.size()]
		var cout := _out(ring, ca, cb)
		turret_c = (ca + cb) * 0.5 - cout * 1.9
	# Dress every non-party face (skipping north party wall against Lindelfelda and far east party wall).
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.8:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		if out.dot(-south) > 0.85 and ml.y < lo.y + 1.5:
			continue  # north party wall
		if out.dot(axis) > 0.85 and ml.x > hi.x - 1.5:
			continue  # east party wall
		var kind := "court"
		if i == corner_i:
			kind = "corner"
		elif out.dot(-axis) > 0.80 and ml.x < lo.x + 3.0:
			kind = "west_street"
		elif out.dot(south) > 0.80 and ml.y > hi.y - 3.5:
			kind = "south_street"
		_pk_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	# Corner turret (+3.0 m above cornice), domed grey cap, and cream stone artichoke finial (1.2 m).
	_pk_turret(turret_c, g)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Pałac pod Karczochem: street faces and the chamfered corner get glowing
## ground-floor shop bays (M_PAVILION), four storeys of kit windows, and iron balconies on the
## first and third upper floors; courtyard wings use kit_panes + sill ledges to keep triangles tight.
func _pk_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur1_front_edge(a, b, out)
	var sills := [g + 4.95, g + 8.15, g + 11.35, g + 14.55]
	var hs := [2.15, 2.15, 2.10, 1.85]
	match kind:
		"corner":
			var cu := w * 0.5
			# Corner shop entrance with warm glowing glass.
			kit_shop_bay(cu, g + 0.45, g + 3.40, minf(1.55, w * 0.34), PK_TRIM, PK_GLASS)
			var keep := _mode
			_mode = M_PAVILION
			var ghw := minf(1.42, w * 0.30)
			_wall(_w(cu - ghw, 0.09), _w(cu + ghw, 0.09), g + 0.55, g + 3.30, _b, PK_SHOP_GLOW)
			_mode = keep
			# Giant corner pilasters framing the focal chamfered SW bay (Street View rhythm).
			kit_pilaster(0.42, g + PK_GROUND_H, g + PK_EAVE_H - 0.50, PK_TRIM, 0.55, 0.14)
			kit_pilaster(w - 0.42, g + PK_GROUND_H, g + PK_EAVE_H - 0.50, PK_TRIM, 0.55, 0.14)
			# Four storeys of focal corner windows with iron balconies on floors 1 and 3.
			for fl in 4:
				var st_win := Win.PEDIMENT if fl == 0 else Win.SILL_HEAD
				kit_window(cu, float(sills[fl]), float(hs[fl]), st_win, PK_TRIM, PK_GLASS, 0.65)
			kit_balcony(cu, float(sills[0]), 0.82, Balcony.IRON, PAL_IRON, PK_TRIM, 0.85)
			kit_balcony(cu, float(sills[2]), 0.82, Balcony.IRON, PAL_IRON, PK_TRIM, 0.85)
		"west_street", "south_street":
			var bays := maxi(1, roundi((w - 1.2) / 3.0))
			var cols := _spread(0.9, w - 0.9, bays)
			# Ground-floor glowing shop bays (and an arched portal door on the longest west face).
			var door_k := bays / 2 if (kind == "west_street" and bays >= 3) else -1
			for k in bays:
				var bu: float = cols[k]
				if k == door_k:
					kit_door(bu, g + 0.25, 3.15, 0.88, PK_TRIM, PAL_OAK, true)
				else:
					var shw := clampf((w - 1.8) / float(bays) * 0.38, 0.65, 1.10)
					kit_shop_bay(bu, g + 0.45, g + 3.40, shw, PK_TRIM, PK_GLASS)
					var keep := _mode
					_mode = M_PAVILION
					_wall(_w(bu - shw + 0.08, 0.09), _w(bu + shw - 0.08, 0.09), g + 0.55, g + 3.30, _b, PK_SHOP_GLOW)
					_mode = keep
			# Upper 4 storeys: framed windows on 1st & 2nd floors, crisp panes + sill bands above.
			for k in bays:
				kit_window(cols[k], float(sills[0]), float(hs[0]), Win.SILL_HEAD, PK_TRIM, PK_GLASS, 0.58)
				kit_window(cols[k], float(sills[1]), float(hs[1]), Win.SILL_HEAD, PK_TRIM, PK_GLASS, 0.58)
			for fl in [2, 3]:
				kit_ledge(0.4, w - 0.4, float(sills[fl]) - 0.18, 0.14, PK_TRIM, 0.10)
				kit_panes(cols, [float(sills[fl])], 1.16, float(hs[fl]), PK_GLASS, 0.06)
			# Small iron balconies on 1st and 3rd floors on the main street front runs.
			if w >= 7.5:
				var bk := bays / 2
				kit_balcony(cols[bk], float(sills[0]), 0.80, Balcony.IRON, PAL_IRON, PK_TRIM, 0.80)
				kit_balcony(cols[bk], float(sills[2]), 0.80, Balcony.IRON, PAL_IRON, PK_TRIM, 0.80)
		_:
			var bays := maxi(1, roundi((w - 1.4) / 3.2))
			var cols := _spread(0.8, w - 0.8, bays)
			var all_sills := [g + 1.15, float(sills[0]), float(sills[1]), float(sills[2]), float(sills[3])]
			kit_panes(cols, all_sills, 1.12, 1.90, PK_GLASS, 0.06)


## Builds Pałac pod Karczochem's corner turret (5.0 m across, rising 3.0 m above the 17.5 m
## cornice), its domed grey cap (#6c7277), and the crowning 1.2 m cream stone artichoke finial.
func _pk_turret(c: Vector2, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var base_y := g + PK_EAVE_H - 0.25
	var drum_top := g + PK_EAVE_H + PK_TURRET_RISE
	var r := 2.45
	var sides := 12
	var drum := _circle(c, r, sides)
	# Flared stone corbel collar anchoring the turret drum cleanly onto the corner cornice.
	_frustum(_circle(c, r * 0.84, sides), g + PK_EAVE_H - 0.75, _circle(c, r + 0.08, sides), base_y + 0.15, PK_TRIM.darkened(0.06))
	# Turret drum anchored into the corner roof mass, with tall lit panes on every second facet.
	_prism(drum, base_y, drum_top, PK_WALL, Color(0, 0, 0, 0), M_STONE)
	for i in sides:
		if i % 2 != 0:
			continue
		var ea := drum[i]
		var eb := drum[(i + 1) % sides]
		var eo := _out(drum, ea, eb)
		var em := (ea + eb) * 0.5 + eo * 0.05
		var eh := (eb - ea) * 0.34
		_mode = _lit(float(i) * 2.1 + c.x, drum_top)
		_wall(em - eh, em + eh, g + PK_EAVE_H + 0.55, drum_top - 0.55, eo, PK_GLASS)
	_mode = M_STONE
	kit_ledge_ring(drum, drum_top - 0.28, 0.34, PK_TRIM, 0.26)
	# Domed grey sheet cap rising 2.3 m in three curved frustum tiers to a small finial plinth.
	var d0 := drum_top + 0.06
	var d1 := d0 + 0.75
	var d2 := d1 + 0.85
	var d3 := d2 + 0.70
	_frustum(_circle(c, r + 0.18, sides), d0, _circle(c, r * 0.92, sides), d1, PK_TURRET_CAP)
	_frustum(_circle(c, r * 0.92, sides), d1, _circle(c, r * 0.62, sides), d2, PK_TURRET_CAP.lightened(0.04))
	_frustum(_circle(c, r * 0.62, sides), d2, _circle(c, 0.55, sides), d3, PK_TURRET_CAP.lightened(0.08), PK_TURRET_CAP)
	# Cream stone artichoke finial (1.2 m tall: stalk base, two layered swelling leaf crowns, bud tip).
	var a0 := d3
	_frustum(_circle(c, 0.42, 8), a0, _circle(c, 0.26, 8), a0 + 0.18, PK_ARTICHOKE.darkened(0.10))
	_frustum(_circle(c, 0.26, 8), a0 + 0.18, _circle(c, 0.56, 8), a0 + 0.54, PK_ARTICHOKE.darkened(0.05))
	_frustum(_circle(c, 0.56, 8), a0 + 0.54, _circle(c, 0.44, 8), a0 + 0.88, PK_ARTICHOKE)
	_pyramid(_circle(c, 0.44, 8), a0 + 0.88, a0 + 1.22, PK_ARTICHOKE.lightened(0.05))
	_mode = keep


# --- Embassy row 2 on al. Ujazdowskie (docs/landmarks/specs/ujazdowskie_row2.md) -----------------
# Five landmarks on the west side of al. Ujazdowskie (fronts facing the avenue, east, +x):
# Ambasada Węgier, Pałacyk Leszczyńskich, Kamienica Szelechowa, Pałacyk Wielopolskich, and
# Ministerstwo Sprawiedliwości. Massing, heights and roof colours follow the 3D Tiles orbits
# (refs/<key>/3dtiles/) and Street View references, built exclusively with facade-kit parts.

## Ambasada Węgier (al. Ujazdowskie / Chopina): white three-storey neo-renaissance palazzo (#eeece6)
## with a rusticated ground floor (deep round-arched Chopina bays, recessed three-bay avenue porch),
## balustrades under first-floor windows, paired corner pilasters, strong cornice, balustraded attic
## (14.0 m) and a flat pale-grey roof with a central vaulted glass skylight (3D Tiles top view).
const AW_NAME := "Ambasada Węgier"
const AW_WALL := Color("#eeece6")           # white neo-renaissance plaster (spec & Street View)
const AW_BASE := Color("#e4e1d8")           # rusticated ground-floor render
const AW_PLINTH := Color("#b8b4ab")         # grey stone plinth (0 - 0.8 m)
const AW_TRIM := Color("#f5f3ee")           # crisp white surrounds, pilasters, cornice, balustrades
const AW_GLASS := Color("#4a5660")          # window glass
const AW_SKYLIGHT := Color("#748692")       # central roof skylight glazing
const AW_DOOR := Color("#5e432f")           # dark wooden entrance doors
const AW_ROOF := Color("#888d91")           # low pale-grey roof deck behind the attic balustrade
const AW_LAMP := Color("#ffd9a0")           # warm entrance night lamps (M_LAMP)
const AW_PLINTH_H := 0.8
const AW_BASE_H := 4.5
const AW_EAVE_H := 13.0
const AW_ATTIC_H := 1.0

## Pałacyk Leszczyńskich (al. Ujazdowskie 24): cream three-storey classical palace (#e3d8bc) with a
## grey stone plinth (#b9b3a5), rusticated ground floor with a central three-arch open loggia on the
## avenue front, white window surrounds, cornice, balustraded parapet (14.0 m) and low grey metal
## hipped roofs (3D Tiles top & orbit views).
const LS_NAME := "Pałacyk Leszczyńskich"
const LS_WALL := Color("#e3d8bc")           # cream classical render (spec & Street View)
const LS_BASE := Color("#d8ccb0")           # rusticated ground-floor base
const LS_PLINTH := Color("#b9b3a5")         # grey stone plinth (0 - 0.85 m)
const LS_TRIM := Color("#f1eee6")           # white window surrounds, cornice and balustrade
const LS_GLASS := Color("#4a5660")          # window glass
const LS_DOOR := Color("#5e432f")           # wooden door inside the ground-floor arcade
const LS_ROOF := Color("#888d92")           # low grey metal hipped roofs (3D Tiles)
const LS_LAMP := Color("#ffd9a0")           # warm entrance lamp inside the arcade (M_LAMP)
const LS_PLINTH_H := 0.85
const LS_BASE_H := 4.5
const LS_EAVE_H := 13.0
const LS_BAL_H := 1.0
const LS_ROOF_RISE := 2.2

## Kamienica Szelechowa (al. Ujazdowskie 18, x~0 z~1318): rich four-storey L-plan eclectic tenement
## in warm cream (#e0d3ad) with rusticated ground floor, round-arched first-floor windows, chunky
## stone balconies on brackets, pilastered corner bays, projecting avenue bay, heavy cornice
## (16.5 m), and patina green copper hipped roofs (#7fa392, 3D Tiles orbits).
const SZL_NAME := "Kamienica Szelechowa"
const SZL_WALL := Color("#e0d3ad")          # warm cream eclectic render (spec & Street View)
const SZL_BASE := Color("#d5c69d")          # rusticated ground floor
const SZL_PLINTH := Color("#afa797")        # stone plinth (0 - 0.75 m)
const SZL_TRIM := Color("#f1ece0")          # pale stone surrounds, balconies, pilasters, cornice
const SZL_GLASS := Color("#4a5660")         # window glass
const SZL_DOOR := Color("#6b4a32")          # arched wooden entrance doors
const SZL_ROOF := Color("#7fa392")          # patina green copper roofs (3D Tiles orbits & spec)
const SZL_LAMP := Color("#ffd9a0")          # warm entrance lamps (M_LAMP)
const SZL_PLINTH_H := 0.75
const SZL_GROUND_H := 4.2
const SZL_EAVE_H := 16.5
const SZL_ROOF_RISE := 3.0

## Pałacyk Wielopolskich (al. Ujazdowskie 15/16): two-storey U-plan pale cream classical palace
## (#e4dcc8, 10.9 m) among trees, with a projecting pilastered avenue middle risalit carrying a
## four-column entrance portico and a low triangular pediment (+2.0 m), plain cornice, and patina
## green copper hipped roofs (#7fa392, 3D Tiles orbits).
const WP_NAME := "Pałacyk Wielopolskich"
const WP_WALL := Color("#e4dcc8")           # pale cream classical plaster (spec & 3D Tiles)
const WP_PLINTH := Color("#b9b3a5")         # grey stone plinth (0 - 0.8 m)
const WP_TRIM := Color("#f1eee6")           # white surrounds, portico, pilasters, pediment, cornice
const WP_GLASS := Color("#4a5660")          # window glass
const WP_DOOR := Color("#6b4a32")           # wooden main entrance door
const WP_ROOF := Color("#7fa392")           # patina green copper hipped roofs (3D Tiles orbits)
const WP_LAMP := Color("#ffd9a0")           # warm portico entrance lamps (M_LAMP)
const WP_PLINTH_H := 0.8
const WP_EAVE_H := 10.9
const WP_PED_H := 2.0
const WP_ROOF_RISE := 2.8

## Ministerstwo Sprawiedliwości (al. Ujazdowskie 11 by Plac na Rozdrożu): large belle-époque block
## in cream render (#e4dccb) over a rusticated ground floor (#cfc6b2), six storeys with rich window
## surrounds, arched fourth-floor windows, balconies, two tall projecting avenue stair pavilions
## with ground-floor portals, a chamfered SW corner wing toward the roundabout, and steep grey metal
## mansard roofs (#7c8186) with dormers (3D Tiles orbits).
const MSP_NAME := "Ministerstwo Sprawiedliwości"
const MSP_WALL := Color("#e4dccb")          # cream belle-époque render (spec & 3D Tiles)
const MSP_BASE := Color("#cfc6b2")          # rusticated ground floor
const MSP_PLINTH := Color("#a8a296")        # stone base plinth
const MSP_TRIM := Color("#f1eee6")          # white frames, pilasters, balustrades, heavy cornice
const MSP_GLASS := Color("#4a5660")         # window glass
const MSP_DOOR := Color("#6b4a32")          # wooden portal doors
const MSP_ROOF := Color("#7c8186")          # steep grey metal mansards and pavilion caps (3D Tiles)
const MSP_LAMP := Color("#ffd9a0")          # warm portal night lamps (M_LAMP)
const MSP_GROUND_H := 4.6
const MSP_CORNICE_H := 18.2                 # heavy projecting cornice above the arched 4th upper floor
const MSP_ATTIC_TOP := 21.4                 # top of the 5th attic storey beneath the mansard eaves
const MSP_PAV_TOP := 23.0                   # top of the two projecting avenue stair pavilion walls
const MSP_MANSARD_H := 3.6                  # steep grey metal mansard rise (to 25.0 m)


## Shared finder for embassy row 2: looks up a named OSM landmark outline via `_landmark`, offsets
## it outward by 0.5 m to replace the map's plain prism, and keeps the raw ring on the site dict.
func _ur2_find(key: String, osm_name: String) -> void:
	var raw := _landmark(osm_name)
	if raw.size() < 3:
		push_error("%s: landmark outline '%s' is missing from centrum.json" % [key, osm_name])
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site(key, [zone])
	if not sites.is_empty() and sites[-1]["key"] == key:
		sites[-1]["raw"] = raw


## Simplifies `raw` to straight runs with Douglas-Peucker (`tol`), rotating first to an extreme
## corner so all real wing corners and projecting pavilions stay sharp, drops near-collinear points,
## and enforces counter-clockwise winding for `_prism` and `_cap`.
func _ur2_simplify(raw: PackedVector2Array, tol: float) -> PackedVector2Array:
	var c := _centre(raw)
	var start := 0
	var best_d := -1.0
	for i in raw.size():
		var d := raw[i].distance_squared_to(c)
		if d > best_d:
			best_d = d
			start = i
	var rot := PackedVector2Array()
	for i in raw.size():
		rot.append(raw[(start + i) % raw.size()])
	var cur := _simplify(rot, tol)
	if cur.size() < 3:
		cur = rot
	var changed := true
	while changed and cur.size() > 3:
		changed = false
		var next := PackedVector2Array()
		var n := cur.size()
		for i in n:
			var prev := cur[(i + n - 1) % n]
			var p := cur[i]
			var nxt := cur[(i + 1) % n]
			var d0 := p - prev
			var d1 := nxt - p
			if d0.length() < 0.45 or d1.length() < 0.45:
				changed = true
				continue
			if d0.normalized().dot(d1.normalized()) > 0.996:
				changed = true
				continue
			next.append(p)
		cur = next
	if Geometry2D.is_polygon_clockwise(cur):
		cur.reverse()
	return cur if cur.size() >= 3 else raw


## Starts a `kit_front` along edge `a->b` oriented so `_b` matches the outward normal `out`.
func _ur2_front_edge(a: Vector2, b: Vector2, out: Vector2) -> float:
	var dir := (b - a).normalized()
	if Vector2(-dir.y, dir.x).dot(out) < 0.0:
		return kit_front(b, a)
	return kit_front(a, b)


## Computes the dominant east-west axis (+u east, perpendicular +v south) of an avenue block from
## its longest edge (rotating N-S edges 90 deg so +u always points east toward al. Ujazdowskie).
func _ur2_axis(ring: PackedVector2Array) -> Vector2:
	var best := Vector2(1.0, 0.0)
	var longest := 0.0
	for i in ring.size():
		var e := ring[(i + 1) % ring.size()] - ring[i]
		if e.length() > longest:
			longest = e.length()
			best = e.normalized()
	if absf(best.y) > absf(best.x):
		if best.y < 0.0:
			best = -best
		return Vector2(best.y, -best.x)
	if best.x < 0.0:
		best = -best
	return best


## Draws rustication grooves (`kit_bands`) along piers between `u0` and `u1`, skipping opening spans
## in `skips` (sorted Vector2(lo, hi)) so grooves never z-fight with windows, doors or arches.
func _ur2_rusticate_piers(u0: float, u1: float, skips: Array, y0: float, y1: float, step: float, col: Color) -> void:
	var cur := u0
	for sp: Vector2 in skips:
		if sp.x - cur > 0.32:
			kit_bands(cur + 0.08, sp.x - 0.08, y0, y1, step, col)
		cur = maxf(cur, sp.y)
	if u1 - cur > 0.32:
		kit_bands(cur + 0.08, u1 - 0.08, y0, y1, step, col)


# --- 1. Ambasada Węgier --------------------------------------------------------------------------

## Finds Ambasada Węgier's OSM outline and registers the `ambasada_wegier` site.
func _find_ambasada_wegier() -> void:
	_ur2_find("ambasada_wegier", AW_NAME)


## Builds Ambasada Węgier: white three-storey neo-renaissance palazzo on the Chopina corner with a
## rusticated ground floor (deep round-arched Chopina bays, recessed three-bay avenue porch with
## terrace balustrade), balustrades under first-floor windows, paired wing pilasters, strong cornice,
## balustraded attic, low grey roof with central glass skylight, and full outline collision.
func _build_ambasada_wegier(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur2_simplify(raw, 0.45)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur2_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Rusticated base (0 - 4.5 m) and white upper storeys (4.5 - 13.0 m) under a low flat grey roof.
	_prism(ring, g - 0.5, g + AW_BASE_H, AW_BASE, none, M_STONE)
	_prism(ring, g + AW_BASE_H, g + AW_EAVE_H, AW_WALL, none, M_STONE)
	_cap(ring, g + AW_EAVE_H - 0.05, AW_ROOF)
	kit_ledge_ring(ring, g - 0.4, AW_PLINTH_H + 0.4, AW_PLINTH, 0.12)
	kit_ledge_ring(ring, g + AW_BASE_H - 0.14, 0.28, AW_TRIM, 0.12)
	kit_ledge_ring(ring, g + 8.85, 0.18, AW_TRIM, 0.08)
	kit_cornice_ring(ring, g + AW_EAVE_H - 0.50, AW_TRIM, 0.50, 0.56)
	# Dress every face of the palazzo: recessed avenue middle, flanking wings, Chopina south front.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.2:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "side"
		if out.dot(axis) > 0.85 and ml.x < hi.x - 0.45:
			kind = "east_recess"
		elif out.dot(axis) > 0.85:
			kind = "east_wing"
		elif out.dot(south) > 0.85 and ln > 15.0:
			kind = "chopina"
		elif out.dot(-axis) > 0.85 and ml.x < lo.x + 1.5:
			kind = "west_party"
		elif out.dot(-south) > 0.85 and ln > 10.0:
			kind = "north"
		_aw_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	_aw_roof(g, lo, hi)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Ambasada Węgier: Chopina south front gets seven bays with deep round-arched
## ground-floor openings and balustrades under first-floor windows; avenue middle gets the three-bay
## portico terrace; flanking wings get corner pilasters; street fronts carry balustraded attics.
func _aw_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur2_front_edge(a, b, out)
	var fa := _o
	var fdir := _a
	var fout := _b
	var sy1 := g + 5.20
	var sy2 := g + 9.25
	var h1 := 2.50
	var h2 := 1.90
	match kind:
		"east_recess":
			_aw_porch(w, g)
			var cols := _spread(1.1, w - 1.1, 3)
			for bu: float in cols:
				kit_window(bu, sy1, h1, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.58)
				kit_window(bu, sy2, h2, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.56)
				# Small dark iron Juliet window-rail bars on 2nd-floor middle bays (Street View).
				_kbox(bu - 0.56, bu + 0.56, 0.08, 0.14, sy2 + 0.56, sy2 + 0.64, PAL_IRON)
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H, Attic.BALUSTRADE)
		"east_wing":
			var cu := w * 0.5
			kit_window(cu, g + 1.45, 2.20, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.62)
			_ur2_rusticate_piers(0.16, w - 0.16, [Vector2(cu - 0.95, cu + 0.95)],
					g + AW_PLINTH_H + 0.12, g + AW_BASE_H - 0.30, 1.10, AW_BASE)
			# Giant corner pilasters framing the single window bay on each projecting avenue wing.
			for pu: float in [0.75, w - 0.75]:
				kit_pilaster(pu, g + AW_BASE_H + 0.18, g + AW_EAVE_H - 0.94, AW_TRIM, 0.64, 0.16)
			# Stone balustrade apron beneath the first-floor wing window.
			_kbox(cu - 0.78, cu + 0.78, 0.01, 0.15, g + AW_BASE_H + 0.18, sy1 - 0.22, AW_WALL.darkened(0.18))
			kit_window(cu, sy1, h1, Win.HOODED, AW_TRIM, AW_GLASS, 0.62)
			kit_window(cu, sy2, h2, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.60)
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H, Attic.BALUSTRADE)
		"chopina":
			var bays := 7
			var cols := _spread(1.6, w - 1.6, bays)
			var skips: Array = []
			for k in bays:
				var bu: float = cols[k]
				if k == 3:
					kit_door(bu, g + AW_PLINTH_H + 0.04, 3.15, 0.92, AW_TRIM, AW_DOOR, true)
					for s: float in [-1.0, 1.0]:
						_lbox(bu + s * 1.25, 0.12, 0.09, 0.08, g + 2.65, g + 2.98, AW_LAMP, M_LAMP, AW_LAMP)
					skips.append(Vector2(bu - 1.38, bu + 1.38))
				elif k >= 1 and k <= 5:
					kit_round_window(fa + fdir * bu, fdir, fout, g + 1.25, g + 2.95, 0.64, AW_TRIM, AW_GLASS)
					skips.append(Vector2(bu - 1.02, bu + 1.02))
				else:
					kit_window(bu, g + 1.45, 2.15, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.58)
					skips.append(Vector2(bu - 0.95, bu + 0.95))
				# Crisp recessed stone balustrade apron panel directly beneath each first-floor window.
				_kbox(bu - 0.74, bu + 0.74, 0.01, 0.15, g + AW_BASE_H + 0.18, sy1 - 0.22, AW_WALL.darkened(0.18))
				kit_window(bu, sy1, h1, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.58)
			_ur2_rusticate_piers(0.16, w - 0.16, skips, g + AW_PLINTH_H + 0.12, g + AW_BASE_H - 0.30, 1.10, AW_BASE)
			kit_ledge(0.45, w - 0.45, sy2 - 0.18, 0.14, AW_TRIM, 0.10)
			kit_ledge(0.45, w - 0.45, sy2 + h2 + 0.06, 0.14, AW_TRIM, 0.10)
			kit_panes(cols, [sy2], 1.14, h2, AW_GLASS, 0.06)
			for pu: float in [0.55, w - 0.55]:
				kit_pilaster(pu, g + AW_BASE_H + 0.18, g + AW_EAVE_H - 0.94, AW_TRIM, 0.56, 0.16)
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H, Attic.BALUSTRADE)
		"north":
			var bays := maxi(4, roundi((w - 2.0) / 3.4))
			var cols := _spread(1.4, w - 1.4, bays)
			kit_ledge(0.4, w - 0.4, sy1 - 0.18, 0.14, AW_TRIM, 0.09)
			kit_ledge(0.4, w - 0.4, sy2 - 0.18, 0.14, AW_TRIM, 0.09)
			kit_panes(cols, [g + 1.45, sy1], 1.16, 2.20, AW_GLASS, 0.06)
			kit_panes(cols, [sy2], 1.16, h2, AW_GLASS, 0.06)
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H * 0.85, Attic.WALL)
		"west_party":
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H * 0.85, Attic.WALL)
		_:
			var bays := maxi(1, roundi((w - 1.6) / 3.4))
			var cols := _spread(0.9, w - 0.9, bays)
			kit_panes(cols, [g + 1.45, sy1], 1.12, 2.15, AW_GLASS, 0.06)
			kit_panes(cols, [sy2], 1.12, h2, AW_GLASS, 0.06)
			kit_attic(0.25, w - 0.25, g + AW_EAVE_H, AW_TRIM, AW_ATTIC_H * 0.85, Attic.WALL)


## Builds Ambasada Węgier's recessed avenue three-bay entrance porch and balustraded first-floor
## terrace (matching front_ambasada_leszczynskich.jpg): four rusticated stone piers flush with the
## wings, shadowed central wooden entrance with warm lamps, and a stone terrace rail above.
func _aw_porch(w: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var depth := 0.96
	# Entrance step platform tucked cleanly clear of the plinth top and flanking wing returns.
	_kbox(0.22, w - 0.22, 0.16, depth + 0.55, g - 0.35, g + AW_PLINTH_H - 0.04, AW_PLINTH.lightened(0.04))
	# Shadowed backing inside the open three-bay porch and central arched wooden entrance door.
	_kbox(0.25, w - 0.25, 0.01, 0.05, g + AW_PLINTH_H + 0.04, g + AW_BASE_H - 0.20, AW_BASE.darkened(0.20))
	kit_face(0.06)
	kit_door(w * 0.5, g + AW_PLINTH_H + 0.04, 3.00, 0.92, AW_TRIM, AW_DOOR, true)
	for s: float in [-1.0, 1.0]:
		_lbox(w * 0.5 + s * 1.32, 0.16, 0.09, 0.08, g + 2.65, g + 2.98, AW_LAMP, M_LAMP, AW_LAMP)
		kit_window(w * 0.5 + s * 2.90, g + 1.35, 2.20, Win.SILL_HEAD, AW_TRIM, AW_GLASS, 0.60)
	kit_face(0.0)
	# Four square porch piers supporting the first-floor terrace slab (4 cm clear of the ring ledge).
	var piers := [0.52, w * 0.5 - 1.52, w * 0.5 + 1.52, w - 0.52]
	for pu: float in piers:
		_kbox(pu - 0.30, pu + 0.30, 0.44, depth, g + AW_PLINTH_H - 0.04, g + AW_BASE_H - 0.18, AW_TRIM)
	_kbox(0.20, w - 0.20, 0.18, depth + 0.10, g + AW_BASE_H - 0.18, g + AW_BASE_H + 0.20, AW_TRIM)
	kit_face(depth - 0.02)
	kit_attic(0.24, w - 0.24, g + AW_BASE_H + 0.20, AW_TRIM, 0.80, Attic.BALUSTRADE)
	kit_face(0.0)
	_mode = keep


## Builds Ambasada Węgier's central vaulted glass skylight standing on the flat pale-grey roof deck
## (seen in refs/ambasada_wegier/3dtiles/ambasada_wegier_top.png).
func _aw_roof(g: float, lo: Vector2, hi: Vector2) -> void:
	_mode = M_STONE
	var deck := g + AW_EAVE_H - 0.04
	var cu := (lo.x + hi.x) * 0.5 + 0.8
	var cv := (lo.y + hi.y) * 0.5 - 0.5
	_lbox(cu, cv, 3.20, 2.60, deck, deck + 0.45, AW_ROOF.lightened(0.08), M_STONE, AW_ROOF)
	_frustum(_rect(cu, cv, 2.95, 2.35), deck + 0.45, _rect(cu, cv, 2.10, 1.50), deck + 1.20,
			AW_SKYLIGHT, AW_SKYLIGHT.lightened(0.08))
	_frustum(_rect(cu, cv, 2.10, 1.50), deck + 1.20, _rect(cu, cv, 1.35, 0.60), deck + 1.55,
			AW_SKYLIGHT.lightened(0.05), AW_ROOF.lightened(0.10))


# --- 2. Pałacyk Leszczyńskich --------------------------------------------------------------------

## Finds Pałacyk Leszczyńskich's OSM outline and registers the `leszczynskich` site.
func _find_leszczynskich() -> void:
	_ur2_find("leszczynskich", LS_NAME)


## Builds Pałacyk Leszczyńskich: cream three-storey classical palace with grey stone plinth,
## rusticated ground floor with a central three-arch open avenue arcade, white window surrounds,
## balustrade over the cornice, low grey metal hipped roofs over both wings, and full collision.
func _build_leszczynskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur2_simplify(raw, 0.55)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur2_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Rusticated cream base (0 - 4.5 m), upper classical storeys (4.5 - 13.0 m), plinth and cornice.
	_prism(ring, g - 0.5, g + LS_BASE_H, LS_BASE, none, M_STONE)
	_prism(ring, g + LS_BASE_H, g + LS_EAVE_H, LS_WALL, none, M_STONE)
	_cap(ring, g + LS_EAVE_H - 0.05, LS_ROOF.darkened(0.18))
	kit_ledge_ring(ring, g - 0.4, LS_PLINTH_H + 0.4, LS_PLINTH, 0.14)
	kit_ledge_ring(ring, g + LS_BASE_H - 0.14, 0.28, LS_TRIM, 0.12)
	kit_ledge_ring(ring, g + 8.75, 0.18, LS_TRIM, 0.08)
	kit_cornice_ring(ring, g + LS_EAVE_H - 0.50, LS_TRIM, 0.50, 0.52)
	# Identify the East avenue front and dress all faces of the two-wing palace.
	var east_i := _edge_facing(ring, axis, 14.0)
	var split_u := lo.x + 15.6
	for p in ring:
		var l := _local(p)
		if l.y < lo.y + 1.5 and l.x < hi.x - 5.0:
			split_u = minf(split_u, l.x)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.2:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "side"
		if i == east_i:
			kind = "avenue"
		elif out.dot(south) > 0.85 and ml.x > split_u + 1.0:
			kind = "south_front"
		elif out.dot(-south) > 0.85 and ml.x > split_u + 1.0:
			kind = "north_front"
		_ls_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	_ls_roof(ring, g, lo, hi, split_u)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Pałacyk Leszczyńskich: the avenue front carries the central three-arch open
## loggia with stone balustrade above, white hooded first-floor windows and cornice balustrade;
## flanks and garden wing carry white window surrounds and panes.
func _ls_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur2_front_edge(a, b, out)
	var sy1 := g + 5.20
	var sy2 := g + 9.20
	var h1 := 2.45
	var h2 := 2.00
	match kind:
		"avenue":
			var bays := 7
			var cols := _spread(1.4, w - 1.4, bays)
			_ls_arcade(w * 0.5, 4.70, g)
			var skips: Array = [Vector2(w * 0.5 - 5.05, w * 0.5 + 5.05)]
			for k in [0, 1, 5, 6]:
				var bu: float = cols[k]
				kit_window(bu, g + 1.45, 2.20, Win.SILL_HEAD, LS_TRIM, LS_GLASS, 0.56)
				skips.append(Vector2(bu - 0.92, bu + 0.92))
			skips.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
			_ur2_rusticate_piers(0.16, w - 0.16, skips, g + LS_PLINTH_H + 0.12, g + LS_BASE_H - 0.30, 1.05, LS_BASE)
			for k in bays:
				var bu: float = cols[k]
				kit_window(bu, sy1, h1, Win.PEDIMENT, LS_TRIM, LS_GLASS, 0.58)
				kit_window(bu, sy2, h2, Win.SILL_HEAD, LS_TRIM, LS_GLASS, 0.56)
			for pu: float in [0.52, w - 0.52]:
				kit_pilaster(pu, g + LS_BASE_H + 0.18, g + LS_EAVE_H - 0.94, LS_TRIM, 0.54, 0.15)
			kit_attic(0.25, w - 0.25, g + LS_EAVE_H, LS_TRIM, LS_BAL_H, Attic.BALUSTRADE)
		"south_front", "north_front":
			var bays := maxi(1, roundi((w - 1.4) / 3.2))
			var cols := _spread(1.1 if w >= 5.0 else w * 0.5, w - 1.1 if w >= 5.0 else w * 0.5, bays)
			for bu: float in cols:
				kit_window(bu, sy1, h1, Win.SILL_HEAD, LS_TRIM, LS_GLASS, 0.56)
			kit_ledge(0.35, w - 0.35, g + 1.28, 0.14, LS_TRIM, 0.09)
			kit_ledge(0.35, w - 0.35, sy2 - 0.18, 0.14, LS_TRIM, 0.09)
			kit_panes(cols, [g + 1.45], 1.14, 2.20, LS_GLASS, 0.06)
			kit_panes(cols, [sy2], 1.14, h2, LS_GLASS, 0.06)
			if w >= 5.0:
				kit_attic(0.25, w - 0.25, g + LS_EAVE_H, LS_TRIM, LS_BAL_H, Attic.BALUSTRADE)
		_:
			var bays := maxi(1, roundi((w - 1.4) / 3.3))
			var cols := _spread(1.0 if w >= 4.2 else w * 0.5, w - 1.0 if w >= 4.2 else w * 0.5, bays)
			kit_ledge(0.35, w - 0.35, sy1 - 0.18, 0.14, LS_TRIM, 0.09)
			kit_ledge(0.35, w - 0.35, sy2 - 0.18, 0.14, LS_TRIM, 0.09)
			kit_panes(cols, [g + 1.45, sy1], 1.14, 2.15, LS_GLASS, 0.06)
			kit_panes(cols, [sy2], 1.14, h2, LS_GLASS, 0.06)


## Builds Pałacyk Leszczyńskich's ground-floor avenue arcade of three big round arches (matching
## refs/leszczynskich/streetview): stone steps, four rusticated piers with plinth bases, three round
## arch spandrels, shadowed loggia backing with arched wooden entrance door and warm night lamp, and
## a crowning stone balustrade at first-floor sill level.
func _ls_arcade(cu: float, hw: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var depth := 1.25
	var y_pl := g + LS_PLINTH_H
	var y_sp := g + 2.55
	var y_top := g + LS_BASE_H - 0.18
	# Three broad entrance steps staying 4 cm below plinth top so no horizontal cap z-fights.
	for k in 3:
		var sd := depth + 0.95 - float(k) * 0.30
		var h_step := (LS_PLINTH_H - 0.04) / 3.0
		var y0 := g - 0.35 if k == 0 else g + float(k) * h_step
		_kbox(cu - hw - 0.30, cu + hw + 0.30, 0.18, sd, y0, g + float(k + 1) * h_step,
				LS_PLINTH.lightened(0.04))
	# Shadowed backing inside the arcade with arched central door, flanking windows and warm lamp.
	_kbox(cu - hw + 0.15, cu + hw - 0.15, 0.01, 0.06, y_pl + 0.04, y_top - 0.02, LS_BASE.darkened(0.24))
	kit_face(0.07)
	kit_door(cu, y_pl + 0.04, 2.95, 0.92, LS_TRIM, LS_DOOR, true)
	_lbox(cu, 0.22, 0.14, 0.10, y_top - 0.45, y_top - 0.18, LS_LAMP, M_LAMP, LS_LAMP)
	for s: float in [-1.0, 1.0]:
		kit_window(cu + s * 3.05, g + 1.55, 1.85, Win.SILL_HEAD, LS_TRIM, LS_GLASS, 0.56)
	kit_face(0.0)
	# Four rusticated arcade piers with grey stone plinth blocks, carrying three round arches.
	var span := (hw * 2.0 - 0.68) / 3.0
	var pier_us := [cu - hw + 0.34, cu - span * 0.5, cu + span * 0.5, cu + hw - 0.34]
	for pu: float in pier_us:
		_kbox(pu - 0.38, pu + 0.38, 0.20, depth + 0.04, g - 0.3, y_pl + 0.30, LS_PLINTH)
		_kbox(pu - 0.34, pu + 0.34, 0.22, depth, y_pl + 0.30, y_top, LS_BASE)
	# Three round arch spandrels across the front of the arcade plus entablature clear of ring ledge.
	for k in 3:
		var u0: float = pier_us[k] + 0.34
		var u1: float = pier_us[k + 1] - 0.34
		_arch(u0, u1, depth, y_sp, y_top, LS_BASE)
	_kbox(cu - hw - 0.06, cu + hw + 0.06, 0.18, depth + 0.12, y_top, g + LS_BASE_H + 0.20, LS_TRIM)
	# Stone balustrade crowning the open arcade at first-floor level.
	kit_face(depth - 0.02)
	kit_attic(cu - hw + 0.08, cu + hw - 0.08, g + LS_BASE_H + 0.20, LS_TRIM, 0.80, Attic.BALUSTRADE)
	kit_face(0.0)
	_mode = keep


## Builds Pałacyk Leszczyńskich's low grey metal hipped roofs over the east front pavilion and the
## west rear wing, measured from `ring` and tucked inside the balustrade (3D Tiles top view).
func _ls_roof(ring: PackedVector2Array, g: float, lo: Vector2, hi: Vector2, split_u: float) -> void:
	_mode = M_STONE
	var eave := g + LS_EAVE_H
	var east_v1 := hi.y - 2.0
	var west_v0 := lo.y + 5.7
	for p in ring:
		var l := _local(p)
		if l.x > hi.x - 1.0 and l.y > 0.0:
			east_v1 = maxf(east_v1, l.y)
		if l.x < lo.x + 1.5 and l.y < 0.0:
			west_v0 = minf(west_v0, l.y)
	# 1. East avenue pavilion hipped roof (N-S ridge, 2.2 m rise).
	var eu0 := split_u + 0.35
	var eu1 := hi.x - 0.35
	var ev0 := lo.y + 0.35
	var ev1 := east_v1 - 0.35
	if eu1 > eu0 + 2.0 and ev1 > ev0 + 2.0:
		_hip((eu0 + eu1) * 0.5, (ev0 + ev1) * 0.5, (eu1 - eu0) * 0.5, (ev1 - ev0) * 0.5,
				eave, LS_ROOF_RISE, LS_ROOF)
	# 2. West rear wing hipped roof (E-W ridge, 0.12 m lower so ridges tuck without z-fighting).
	var wu0 := lo.x + 0.35
	var wu1 := split_u + 1.40
	var wv0 := west_v0 + 0.35
	var wv1 := hi.y - 0.65
	if wu1 > wu0 + 2.0 and wv1 > wv0 + 2.0:
		_hip((wu0 + wu1) * 0.5, (wv0 + wv1) * 0.5, (wu1 - wu0) * 0.5, (wv1 - wv0) * 0.5,
				eave, LS_ROOF_RISE - 0.12, LS_ROOF)


# --- 3. Kamienica Szelechowa ---------------------------------------------------------------------

## Finds Kamienica Szelechowa's OSM outline (al. Ujazdowskie 18, near x~0 z~1318) and registers
## the `szelechowa` site. Verifies the match is the Ujazdowskie tenement, not Mikołaja Szelechowa.
func _find_szelechowa() -> void:
	var raw := _landmark(SZL_NAME)
	if raw.size() < 3:
		push_error("szelechowa: landmark outline '%s' is missing from centrum.json" % SZL_NAME)
		return
	var c := _centre(raw)
	if c.distance_to(Vector2(0.0, 1318.0)) > 80.0:
		raw = _landmark_near(SZL_NAME, Vector2(0.0, 1318.0), 80.0)
	if raw.size() < 3:
		push_error("szelechowa: '%s' near (0, 1318) is missing from centrum.json" % SZL_NAME)
		return
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	_add_site("szelechowa", [zone])
	if not sites.is_empty() and sites[-1]["key"] == "szelechowa":
		sites[-1]["raw"] = raw


## Builds Kamienica Szelechowa: four-storey warm cream eclectic L-plan tenement (16.5 m) with
## rusticated ground floor, round-arched first-floor windows, chunky stone balconies on brackets,
## pilastered corner bays, projecting avenue bay, heavy cornice, patina green copper hipped roofs
## (3.0 m rise, 3D Tiles orbits), and full outline collision.
func _build_szelechowa(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur2_simplify(raw, 0.55)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur2_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Rusticated ground floor (0 - 4.2 m), three eclectic upper storeys (4.2 - 16.5 m), heavy cornice.
	_prism(ring, g - 0.5, g + SZL_GROUND_H, SZL_BASE, none, M_STONE)
	_prism(ring, g + SZL_GROUND_H, g + SZL_EAVE_H, SZL_WALL, none, M_STONE)
	_cap(ring, g + SZL_EAVE_H - 0.05, SZL_ROOF.darkened(0.20))
	kit_ledge_ring(ring, g - 0.4, SZL_PLINTH_H + 0.4, SZL_PLINTH, 0.12)
	kit_ledge_ring(ring, g + SZL_GROUND_H - 0.14, 0.28, SZL_TRIM, 0.14)
	kit_ledge_ring(ring, g + 8.30, 0.20, SZL_TRIM, 0.10)
	kit_ledge_ring(ring, g + 12.15, 0.20, SZL_TRIM, 0.10)
	kit_cornice_ring(ring, g + SZL_EAVE_H - 0.60, SZL_TRIM, 0.60, 0.62)
	# Dress every exposed face (skipping north and west party walls against taller neighbours).
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.4:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		if out.dot(-south) > 0.85 and ml.y < lo.y + 1.5:
			continue  # north party wall against al. Ujazdowskie 20
		if out.dot(-axis) > 0.85 and ml.x < lo.x + 1.5:
			continue  # west party wall against taller white office block
		var kind := "court"
		if out.dot(south) > 0.85 and ln > 25.0:
			kind = "south_street"
		elif out.dot(axis) > 0.35 and ml.x > hi.x - 4.5:
			kind = "east_avenue"
		_sz_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	_sz_roof(ring, g, lo, hi)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Kamienica Szelechowa: street fronts get round-arched first-floor windows,
## second-floor windows with chunky stone balconies on brackets, pilastered corner bays, arched
## wooden portals with warm night lamps, and attic windows tucked under the heavy cornice.
func _sz_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur2_front_edge(a, b, out)
	var fa := _o
	var fdir := _a
	var fout := _b
	var sy0 := g + 1.25
	var sy1 := g + 5.00
	var sp1 := g + 6.95
	var sy2 := g + 8.95
	var sy3 := g + 12.80
	match kind:
		"south_street":
			var bays := 13
			var cols := _spread(1.5, w - 1.5, bays)
			var gf_cols: Array[float] = []
			var skips: Array = []
			for k in bays:
				var bu: float = cols[k]
				if k == 3 or k == 11:
					kit_door(bu, g + SZL_PLINTH_H + 0.04, 3.05, 0.88, SZL_TRIM, SZL_DOOR, true)
					_lbox(bu + 1.15, 0.14, 0.10, 0.08, g + 2.75, g + 3.08, SZL_LAMP, M_LAMP, SZL_LAMP)
					skips.append(Vector2(bu - 1.28, bu + 1.28))
				else:
					gf_cols.append(bu)
					skips.append(Vector2(bu - 0.88, bu + 0.88))
				# Round-arched first-floor windows across the whole eclectic tenement front.
				kit_round_window(fa + fdir * bu, fdir, fout, sy1, sp1, 0.58, SZL_TRIM, SZL_GLASS)
				kit_window(bu, sy2, 2.20, Win.SILL_HEAD, SZL_TRIM, SZL_GLASS, 0.56)
			kit_panes(gf_cols, [sy0], 1.12, 2.25, SZL_GLASS, 0.06)
			_ur2_rusticate_piers(0.15, w - 0.15, skips, g + SZL_PLINTH_H + 0.12, g + SZL_GROUND_H - 0.25, 1.15, SZL_BASE)
			# Chunky stone balconies on corbel brackets on the second floor (Street View & spec).
			for bk: int in [1, 5, 8, 11]:
				kit_balcony(cols[bk], sy2, 1.10, Balcony.STONE, SZL_TRIM, SZL_TRIM.darkened(0.06), 1.05)
			# Top mezzanine storey windows tucked under the heavy projecting cornice.
			kit_ledge(0.4, w - 0.4, sy3 - 0.18, 0.14, SZL_TRIM, 0.09)
			kit_panes(cols, [sy3], 1.12, 1.80, SZL_GLASS, 0.06)
			# Pilastered corner bays and focal bay dividers.
			for pu: float in [0.55, (cols[2] + cols[3]) * 0.5, (cols[9] + cols[10]) * 0.5, w - 0.55]:
				kit_pilaster(pu, g + SZL_GROUND_H + 0.18, g + SZL_EAVE_H - 1.04, SZL_TRIM, 0.56, 0.16)
		"east_avenue":
			var bays := clampi(roundi((w - 1.2) / 3.1), 1, 3)
			var cols := _spread(1.1 if w >= 4.2 else w * 0.5, w - 1.1 if w >= 4.2 else w * 0.5, bays)
			var gf_cols: Array[float] = []
			for k in bays:
				var bu: float = cols[k]
				if bays == 1 and w >= 3.3 and w <= 3.8 and out.dot(Vector2(1.0, 0.0)) > 0.85:
					kit_door(bu, g + SZL_PLINTH_H + 0.04, 3.05, 0.86, SZL_TRIM, SZL_DOOR, true)
					_lbox(bu + 1.08, 0.14, 0.10, 0.08, g + 2.75, g + 3.08, SZL_LAMP, M_LAMP, SZL_LAMP)
				else:
					gf_cols.append(bu)
				kit_round_window(fa + fdir * bu, fdir, fout, sy1, sp1, 0.56, SZL_TRIM, SZL_GLASS)
				kit_window(bu, sy2, 2.20, Win.SILL_HEAD, SZL_TRIM, SZL_GLASS, 0.54)
			if not gf_cols.is_empty():
				kit_panes(gf_cols, [sy0], 1.10, 2.25, SZL_GLASS, 0.06)
			if w >= 6.0:
				kit_balcony(cols[bays / 2], sy2, 1.05, Balcony.STONE, SZL_TRIM, SZL_TRIM.darkened(0.06), 1.00)
				for pu: float in [0.52, w - 0.52]:
					kit_pilaster(pu, g + SZL_GROUND_H + 0.18, g + SZL_EAVE_H - 1.04, SZL_TRIM, 0.54, 0.16)
			elif bays == 1 and w >= 3.3 and out.dot(Vector2(1.0, 0.0)) > 0.85:
				kit_balcony(cols[0], sy2, 0.95, Balcony.STONE, SZL_TRIM, SZL_TRIM.darkened(0.06), 0.95)
			kit_ledge(0.3, w - 0.3, sy3 - 0.18, 0.14, SZL_TRIM, 0.09)
			kit_panes(cols, [sy3], 1.10, 1.80, SZL_GLASS, 0.06)
		_:
			var bays := maxi(1, roundi((w - 1.4) / 3.4))
			var cols := _spread(0.9, w - 0.9, bays)
			kit_panes(cols, [sy0, sy1, sy2], 1.12, 2.05, SZL_GLASS, 0.06)
			kit_panes(cols, [sy3], 1.12, 1.75, SZL_GLASS, 0.06)


## Builds Kamienica Szelechowa's patina green copper hipped roofs (#7fa392) over both arms of its
## L-plan and the projecting East avenue bay (3D Tiles top & orbit views).
func _sz_roof(ring: PackedVector2Array, g: float, lo: Vector2, hi: Vector2) -> void:
	_mode = M_STONE
	var eave := g + SZL_EAVE_H
	var wing_v0 := hi.y - 8.8
	var east_u0 := hi.x - 19.2
	var east_u1 := hi.x - 2.5
	var bay_v_sum := 0.0
	var bay_v_cnt := 0
	for p in ring:
		var l := _local(p)
		if l.x < lo.x + 1.5 and l.y < hi.y - 3.0:
			wing_v0 = minf(wing_v0, l.y)
		if l.y < lo.y + 1.5 and l.x < hi.x - 8.0:
			east_u0 = minf(east_u0, l.x)
		if l.y > hi.y - 1.5 and l.x > hi.x - 6.0:
			east_u1 = maxf(east_u1, l.x)
		if l.x > hi.x - 0.8:
			bay_v_sum += l.y
			bay_v_cnt += 1
	# 1. Long South wing copper hipped roof (E-W ridge, 3.0 m rise).
	var su0 := lo.x + 0.25
	var su1 := east_u1 - 0.20
	var sv0 := wing_v0 + 0.20
	var sv1 := hi.y - 0.20
	_hip((su0 + su1) * 0.5, (sv0 + sv1) * 0.5, (su1 - su0) * 0.5, (sv1 - sv0) * 0.5,
			eave, SZL_ROOF_RISE, SZL_ROOF)
	# 2. East avenue wing copper hipped roof (N-S ridge, tucked 0.12 m below main ridge).
	var eu0 := east_u0 + 0.25
	var eu1 := east_u1 - 0.25
	var ev0 := lo.y + 0.25
	var ev1 := hi.y - 0.30
	_hip((eu0 + eu1) * 0.5, (ev0 + ev1) * 0.5, (eu1 - eu0) * 0.5, (ev1 - ev0) * 0.5,
			eave, SZL_ROOF_RISE - 0.12, SZL_ROOF)
	# 3. Copper roof cap over the projecting East avenue bay (merged cleanly into the east slope).
	var bay_cv := bay_v_sum / float(bay_v_cnt) if bay_v_cnt > 0 else (lo.y + hi.y) * 0.5 - 2.0
	var bu0 := east_u1 - 2.0
	var bu1 := hi.x - 0.25
	if bu1 > bu0 + 1.2:
		_hip((bu0 + bu1) * 0.5, bay_cv, (bu1 - bu0) * 0.5, 3.2, eave, SZL_ROOF_RISE - 0.45, SZL_ROOF)


# --- 4. Pałacyk Wielopolskich --------------------------------------------------------------------

## Finds Pałacyk Wielopolskich's OSM outline and registers the `wielopolskich` site.
func _find_wielopolskich() -> void:
	_ur2_find("wielopolskich", WP_NAME)


## Builds Pałacyk Wielopolskich: two-storey pale cream U-plan classical palace (10.9 m) among trees,
## with a projecting pilastered avenue middle risalit carrying a four-column Tuscan portico and low
## triangular pediment (+2.0 m), plain cornice, patina green copper hipped roofs (#7fa392, 3D Tiles
## orbits) over all three wings, and full outline collision.
func _build_wielopolskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur2_simplify(raw, 0.85)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur2_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Two-storey pale cream body (0 - 10.9 m), plinth, mid-storey string course and plain cornice.
	_prism(ring, g - 0.5, g + WP_EAVE_H, WP_WALL, none, M_STONE)
	_cap(ring, g + WP_EAVE_H - 0.05, WP_ROOF.darkened(0.20))
	kit_ledge_ring(ring, g - 0.4, WP_PLINTH_H + 0.4, WP_PLINTH, 0.12)
	kit_ledge_ring(ring, g + 5.15, 0.24, WP_TRIM, 0.10)
	kit_cornice_ring(ring, g + WP_EAVE_H - 0.46, WP_TRIM, 0.46, 0.50)
	# Identify the East avenue front and the projecting North risalit of the east pavilion.
	var east_i := _edge_facing(ring, axis, 14.0)
	var north_ris_i := -1
	var north_ris_cu := hi.x - 10.5
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		if out.dot(-south) > 0.85 and ml.y < lo.y + 1.0 and ln >= 7.0:
			north_ris_i = i
			north_ris_cu = ml.x
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.6:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "side"
		if i == east_i:
			kind = "avenue"
		elif i == north_ris_i:
			kind = "north_risalit"
		elif out.dot(-south) > 0.85 and ml.y > lo.y + 5.0:
			kind = "courtyard"
		_wp_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	_wp_roof(ring, g, lo, hi, north_ris_cu)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Pałacyk Wielopolskich: the East avenue front gets the projecting middle
## risalit with four-column Tuscan entrance portico, giant pilasters and low pediment; the north
## risalit gets framed classical windows and a low pediment; courtyard and outer wings get panes.
func _wp_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur2_front_edge(a, b, out)
	var sy0 := g + 1.45
	var sy1 := g + 5.95
	var h0 := 2.45
	var h1 := 2.55
	match kind:
		"avenue":
			var cu := w * 0.5
			var mid_hw := minf(3.8, w * 0.28)
			_wp_portico(cu, mid_hw, g)
			# Flanking bays on either side of the projecting central risalit + corner pilasters.
			for side: float in [-1.0, 1.0]:
				var u_in := cu + side * (mid_hw + 0.45)
				var u_out := w - 1.1 if side > 0.0 else 1.1
				var span := absf(u_out - u_in)
				if span >= 2.2:
					var b_lo := minf(u_in, u_out)
					var b_hi := maxf(u_in, u_out)
					var cnt := clampi(roundi(span / 3.3), 1, 2)
					kit_window_grid(b_lo, b_hi, cnt, [sy0], h0, Win.SILL_HEAD, WP_TRIM, WP_GLASS, 0.58)
					kit_window_grid(b_lo, b_hi, cnt, [sy1], h1, Win.PEDIMENT, WP_TRIM, WP_GLASS, 0.58)
			for pu: float in [0.52, w - 0.52]:
				kit_pilaster(pu, g + WP_PLINTH_H + 0.08, g + WP_EAVE_H - 0.90, WP_TRIM, 0.54, 0.15)
		"north_risalit":
			var cols := _spread(1.3, w - 1.3, 3)
			for bu: float in cols:
				kit_window(bu, sy0, h0, Win.SILL_HEAD, WP_TRIM, WP_GLASS, 0.56)
				kit_window(bu, sy1, h1, Win.HOODED, WP_TRIM, WP_GLASS, 0.56)
			for pu: float in [0.55, w - 0.55]:
				kit_pilaster(pu, g + WP_PLINTH_H + 0.08, g + WP_EAVE_H - 0.90, WP_TRIM, 0.52, 0.14)
			kit_pediment(w * 0.5, w * 0.48, g + WP_EAVE_H, 1.55, WP_TRIM, WP_ROOF, 0.55)
		"courtyard":
			var bays := maxi(2, roundi((w - 1.6) / 3.1))
			var cols := _spread(1.1, w - 1.1, bays)
			kit_ledge(0.4, w - 0.4, sy0 - 0.18, 0.14, WP_TRIM, 0.09)
			kit_ledge(0.4, w - 0.4, sy1 - 0.18, 0.14, WP_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.16, h0, WP_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.16, h1, WP_GLASS, 0.06)
		_:
			var bays := maxi(1, roundi((w - 1.8) / 3.4))
			var cols := _spread(1.1 if w >= 4.5 else w * 0.5, w - 1.1 if w >= 4.5 else w * 0.5, bays)
			kit_ledge(0.4, w - 0.4, sy1 - 0.18, 0.14, WP_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.14, h0, WP_GLASS, 0.06)
			kit_panes(cols, [sy1], 1.14, h1, WP_GLASS, 0.06)


## Builds Pałacyk Wielopolskich's projecting East avenue middle risalit (1.0 m forward): four-column
## ground-floor Tuscan entrance portico carrying a balustraded terrace, wooden main door with warm
## lamps, four giant classical pilasters framing the first-floor triple window, and a low pediment.
func _wp_portico(cu: float, hw: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	var proj := 1.00
	# Projecting middle risalit mass (1.0 m proud of the avenue wall, top tucked inside its cornice).
	_kbox(cu - hw, cu + hw, -0.15, proj, g - 0.5, g + WP_EAVE_H - 0.10, WP_WALL)
	_kbox(cu - hw - 0.12, cu + hw + 0.12, 0.16, proj + 0.12, g - 0.4, g + WP_PLINTH_H + 0.04, WP_PLINTH)
	_kbox(cu - hw - 0.12, cu + hw + 0.12, 0.16, proj + 0.12, g + 5.10, g + 5.44, WP_TRIM)
	_kbox(cu - hw - 0.35, cu + hw + 0.35, 0.18, proj + 0.48, g + WP_EAVE_H - 0.50, g + WP_EAVE_H + 0.04, WP_TRIM)
	# Four-column Tuscan entrance portico projecting 2.0 m ahead of the risalit with steps & terrace.
	var port_hw := hw * 0.84
	var port_v := proj + 2.05
	var step_h := (WP_PLINTH_H - 0.04) / 3.0
	for k in 3:
		var sd := port_v + 0.85 - float(k) * 0.28
		var y0 := g - 0.35 if k == 0 else g + float(k) * step_h
		_kbox(cu - port_hw - 0.35, cu + port_hw + 0.35, proj + 0.14, sd, y0,
				g + float(k + 1) * step_h, WP_PLINTH.lightened(0.04))
	kit_colonnade(cu - port_hw + 0.36, cu + port_hw - 0.36, 4, port_v - 0.28,
			g + WP_PLINTH_H - 0.04, g + 4.92, WP_TRIM, 0.22, Order.TUSCAN)
	_kbox(cu - port_hw - 0.10, cu + port_hw + 0.10, proj + 0.14, port_v + 0.10, g + 4.92, g + 5.40, WP_TRIM)
	kit_face(port_v - 0.02)
	kit_attic(cu - port_hw + 0.05, cu + port_hw - 0.05, g + 5.40, WP_TRIM, 0.82, Attic.BALUSTRADE)
	# Risalit front face: wooden door + warm night lamps, first-floor triple window & four pilasters.
	kit_face(proj)
	kit_door(cu, g + WP_PLINTH_H + 0.06, 3.30, 0.95, WP_TRIM, WP_DOOR, false)
	for s: float in [-1.0, 1.0]:
		_lbox(cu + s * 1.32, proj + 0.14, 0.10, 0.08, g + 2.85, g + 3.18, WP_LAMP, M_LAMP, WP_LAMP)
		kit_window(cu + s * 1.95, g + 5.95, 2.50, Win.SILL_HEAD, WP_TRIM, WP_GLASS, 0.48)
	kit_window(cu, g + 5.95, 2.55, Win.SILL_HEAD, WP_TRIM, WP_GLASS, 0.56)
	for pu: float in [cu - hw + 0.42, cu - 1.02, cu + 1.02, cu + hw - 0.42]:
		kit_pilaster(pu, g + 5.46, g + WP_EAVE_H - 0.54, WP_TRIM, 0.46, 0.16)
	# Low classical triangular pediment crowning the risalit (2.0 m rise, green copper slopes).
	kit_pediment(cu, hw + 0.28, g + WP_EAVE_H + 0.04, WP_PED_H, WP_TRIM, WP_ROOF, 0.55, WP_WALL.darkened(0.08))
	kit_face(0.0)
	_mode = keep


## Builds Pałacyk Wielopolskich's patina green copper hipped roofs (#7fa392) over all three arms of
## its U-plan (east pavilion + north risalit, central courtyard wing, west wing; 3D Tiles top view).
func _wp_roof(ring: PackedVector2Array, g: float, lo: Vector2, hi: Vector2, north_ris_cu: float) -> void:
	_mode = M_STONE
	var eave := g + WP_EAVE_H
	var east_u0 := hi.x - 21.1
	var west_u1 := lo.x + 12.3
	var mid_v0 := hi.y - 8.1
	var north_v0 := lo.y + 1.9
	for p in ring:
		var l := _local(p)
		if l.x > hi.x - 24.0 and l.x < hi.x - 16.0 and l.y < lo.y + 5.0:
			east_u0 = minf(east_u0, l.x)
		if l.x > lo.x + 8.0 and l.x < lo.x + 15.0 and l.y < lo.y + 5.0:
			west_u1 = maxf(west_u1, l.x)
		if l.x > lo.x + 18.0 and l.x < hi.x - 24.0 and l.y < hi.y - 4.0:
			mid_v0 = minf(mid_v0, l.y)
	# 1. East main palace pavilion hipped roof (2.8 m rise).
	var eu0 := east_u0 + 0.25
	var eu1 := hi.x - 0.35
	var ev0 := north_v0 + 0.25
	var ev1 := hi.y - 0.45
	_hip((eu0 + eu1) * 0.5, (ev0 + ev1) * 0.5, (eu1 - eu0) * 0.5, (ev1 - ev0) * 0.5,
			eave, WP_ROOF_RISE, WP_ROOF)
	# 2. North projecting risalit cross-hip roof (tucked cleanly into the east pavilion slope).
	_hip(north_ris_cu, (lo.y + 0.25 + north_v0 + 3.0) * 0.5, 4.35, (north_v0 + 3.0 - (lo.y + 0.25)) * 0.5,
			eave, WP_ROOF_RISE - 0.45, WP_ROOF)
	# 3. Central courtyard wing hipped roof (E-W ridge, tucked 0.14 m under the east pavilion).
	var mu0 := west_u1 - 2.0
	var mu1 := east_u0 + 1.5
	var mv0 := mid_v0 + 0.25
	var mv1 := hi.y - 0.35
	if mu1 > mu0 + 4.0 and mv1 > mv0 + 2.0:
		_hip((mu0 + mu1) * 0.5, (mv0 + mv1) * 0.5, (mu1 - mu0) * 0.5, (mv1 - mv0) * 0.5,
				eave, WP_ROOF_RISE - 0.14, WP_ROOF)
		# Small cross-hip over the projecting central courtyard bay (3D Tiles top view).
		_hip(lo.x + 20.0, (mv0 - 1.45 + mv1 - 1.0) * 0.5, 1.75, (mv1 - mv0 + 0.45) * 0.5,
				eave, WP_ROOF_RISE - 0.45, WP_ROOF)
	# 4. West courtyard wing hipped roof (N-S ridge, tucked 0.08 m under the east pavilion).
	var wu0 := lo.x + 0.30
	var wu1 := west_u1 - 0.10
	var wv0 := lo.y + 1.95
	var wv1 := hi.y - 0.35
	if wu1 > wu0 + 2.0 and wv1 > wv0 + 2.0:
		_hip((wu0 + wu1) * 0.5, (wv0 + wv1) * 0.5, (wu1 - wu0) * 0.5, (wv1 - wv0) * 0.5,
				eave, WP_ROOF_RISE - 0.08, WP_ROOF)


# --- 5. Ministerstwo Sprawiedliwości -------------------------------------------------------------

## Finds Ministerstwo Sprawiedliwości's OSM outline and registers `ministerstwo_sprawiedliwosci`.
func _find_ministerstwo_sprawiedliwosci() -> void:
	_ur2_find("ministerstwo_sprawiedliwosci", MSP_NAME)


## Builds Ministerstwo Sprawiedliwości: large belle-époque cream block (0 - 25.0 m) on al.
## Ujazdowskie by Plac na Rozdrożu with rusticated ground floor, six storeys of rich window
## surrounds (round-arched fourth floor) and balconies, two tall projecting avenue stair pavilions
## with ground-floor stone portals, a chamfered SW corner wing, steep grey metal mansards with
## dormers, and full outline collision.
func _build_ministerstwo_sprawiedliwosci(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _ur2_simplify(raw, 0.75)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	var axis := _ur2_axis(ring)
	var south := Vector2(-axis.y, axis.x)
	var block_o := _centre(ring)
	_o = block_o
	_a = axis
	_b = south
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	# Rusticated ground floor (0 - 4.6 m), upper belle-époque storeys + attic (4.6 - 21.4 m).
	_prism(ring, g - 0.5, g + MSP_GROUND_H, MSP_BASE, none, M_STONE)
	_prism(ring, g + MSP_GROUND_H, g + MSP_ATTIC_TOP, MSP_WALL, none, M_STONE)
	_cap(ring, g + MSP_ATTIC_TOP - 0.05, MSP_ROOF.darkened(0.20))
	kit_ledge_ring(ring, g - 0.4, 1.15, MSP_PLINTH, 0.12)
	kit_ledge_ring(ring, g + MSP_GROUND_H - 0.16, 0.30, MSP_TRIM, 0.14)
	kit_cornice_ring(ring, g + MSP_CORNICE_H - 0.55, MSP_TRIM, 0.55, 0.60)
	kit_ledge_ring(ring, g + MSP_ATTIC_TOP - 0.34, 0.34, MSP_TRIM, 0.28)
	# Collect the two projecting East avenue stair pavilions and the chamfered SW corner edge.
	var pav_vs: Array[Vector2] = []
	var sw_edge: Array = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		var out := _out(ring, a, b)
		var la := _local(a)
		var lb := _local(b)
		var ml := (la + lb) * 0.5
		if out.dot(axis) > 0.85 and ml.x > hi.x - 1.0 and ln >= 5.5 and ln <= 9.5:
			pav_vs.append(Vector2(minf(la.y, lb.y), maxf(la.y, lb.y)))
		elif out.dot((-axis + south).normalized()) > 0.75 and ln >= 8.0:
			sw_edge = [a, b, out]
	pav_vs.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.x < y.x)
	# Dress every significant face of the block.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 2.8:
			continue
		var out := _out(ring, a, b)
		var ml := _local((a + b) * 0.5)
		var kind := "rear"
		if out.dot(axis) > 0.85 and ml.x > hi.x - 1.0 and ln >= 5.5 and ln <= 9.5:
			kind = "pavilion"
		elif out.dot(axis) > 0.85 and ml.x > hi.x - 3.2:
			kind = "avenue"
		elif out.dot(south) > 0.85 and ml.y > hi.y - 2.0 and ln > 12.0:
			kind = "south_front"
		elif out.dot((-axis + south).normalized()) > 0.75 and ln >= 8.0:
			kind = "corner_sw"
		_ms_dress_face(a, b, out, g, kind)
		_o = block_o
		_a = axis
		_b = south
	_ms_roof(g, lo, hi, pav_vs, sw_edge)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Ministerstwo Sprawiedliwości: East avenue wings get rusticated ground floors,
## vertical pilasters, round-arched fourth-floor windows, stone balconies and attic balustrades; the
## two projecting pavilions carry monumental stone ground-floor portals; south & SW corner faces get
## full six-storey belle-époque grids; courtyard rear walls use efficient `kit_panes` + ledges.
func _ms_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := _ur2_front_edge(a, b, out)
	var fa := _o
	var fdir := _a
	var fout := _b
	var sy0 := g + 1.25
	var mid_sills := [g + 5.30, g + 8.35, g + 11.40]
	var sy4 := g + 14.55
	var sp4 := g + 16.05
	var sy5 := g + 18.75
	match kind:
		"pavilion":
			# Two-bay vertical stair pavilion with monumental ground-floor portal and corner pilasters.
			_ms_portal(w * 0.5, g)
			var cols := _spread(1.4, w - 1.4, 2)
			for sy_v: float in mid_sills:
				kit_ledge(0.35, w - 0.35, sy_v - 0.16, 0.14, MSP_TRIM, 0.09)
			kit_panes(cols, mid_sills, 1.14, 1.95, MSP_GLASS, 0.06)
			for bu: float in cols:
				kit_window(bu, sy4, 1.95, Win.SILL, MSP_TRIM, MSP_GLASS, 0.56)
				kit_window(bu, sy5, 1.85, Win.SILL, MSP_TRIM, MSP_GLASS, 0.54)
			for pu: float in [0.48, w - 0.48]:
				kit_pilaster(pu, g + MSP_GROUND_H + 0.18, g + MSP_CORNICE_H - 0.98, MSP_TRIM, 0.52, 0.16)
		"avenue":
			var bays := clampi(roundi((w - 1.6) / 3.5), 3, 7)
			var cols := _spread(1.4, w - 1.4, bays)
			var skips: Array = []
			for bu: float in cols:
				skips.append(Vector2(bu - 0.88, bu + 0.88))
				# Round-arched 4th-floor windows right under the heavy cornice (3D Tiles face270).
				kit_round_window(fa + fdir * bu, fdir, fout, sy4, sp4, 0.56, MSP_TRIM, MSP_GLASS)
			kit_ledge(0.35, w - 0.35, sy0 - 0.16, 0.14, MSP_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.16, 2.30, MSP_GLASS, 0.06)
			_ur2_rusticate_piers(0.18, w - 0.18, skips, g + 1.15, g + MSP_GROUND_H - 0.25, 1.25, MSP_BASE)
			for sy_v: float in [float(mid_sills[0]), float(mid_sills[1]), float(mid_sills[2]), sy5]:
				kit_ledge(0.35, w - 0.35, sy_v - 0.16, 0.14, MSP_TRIM, 0.09)
			kit_panes(cols, mid_sills, 1.18, 2.00, MSP_GLASS, 0.06)
			kit_panes(cols, [sy5], 1.14, 1.85, MSP_GLASS, 0.06)
			# Giant vertical pilasters framing the outer and middle bay pairs.
			kit_pilaster(0.50, g + MSP_GROUND_H + 0.18, g + MSP_CORNICE_H - 0.98, MSP_TRIM, 0.52, 0.16)
			kit_pilaster(w - 0.50, g + MSP_GROUND_H + 0.18, g + MSP_CORNICE_H - 0.98, MSP_TRIM, 0.52, 0.16)
			if bays >= 6:
				kit_balcony(cols[bays / 2], float(mid_sills[0]), 1.15, Balcony.STONE, MSP_TRIM, MSP_TRIM.darkened(0.06), 0.95)
				kit_balcony(cols[bays / 2], float(mid_sills[2]), 1.15, Balcony.IRON, PAL_IRON, MSP_TRIM, 0.85)
			kit_attic(0.25, w - 0.25, g + MSP_ATTIC_TOP, MSP_TRIM, 0.72, Attic.WALL)
		"south_front", "corner_sw":
			var bays := clampi(roundi((w - 1.6) / 3.5), 2, 6)
			var cols := _spread(1.4, w - 1.4, bays)
			var skips: Array = []
			for bu: float in cols:
				skips.append(Vector2(bu - 0.88, bu + 0.88))
				kit_round_window(fa + fdir * bu, fdir, fout, sy4, sp4, 0.54, MSP_TRIM, MSP_GLASS)
			kit_ledge(0.35, w - 0.35, sy0 - 0.16, 0.14, MSP_TRIM, 0.09)
			kit_panes(cols, [sy0], 1.16, 2.30, MSP_GLASS, 0.06)
			_ur2_rusticate_piers(0.18, w - 0.18, skips, g + 1.15, g + MSP_GROUND_H - 0.25, 1.25, MSP_BASE)
			kit_ledge(0.35, w - 0.35, sy5 - 0.16, 0.14, MSP_TRIM, 0.09)
			kit_panes(cols, mid_sills, 1.18, 2.00, MSP_GLASS, 0.06)
			kit_panes(cols, [sy5], 1.14, 1.80, MSP_GLASS, 0.06)
			for pu: float in [0.50, w - 0.50]:
				kit_pilaster(pu, g + MSP_GROUND_H + 0.18, g + MSP_CORNICE_H - 0.98, MSP_TRIM, 0.52, 0.16)
			if kind == "corner_sw":
				var cu_b: float = cols[bays / 2]
				kit_balcony(cu_b, float(mid_sills[0]), 1.10, Balcony.STONE, MSP_TRIM, MSP_TRIM.darkened(0.06), 0.95)
		_:
			var bays := maxi(1, roundi((w - 1.6) / 3.6))
			var cols := _spread(1.0 if w >= 4.2 else w * 0.5, w - 1.0 if w >= 4.2 else w * 0.5, bays)
			kit_panes(cols, [sy0, float(mid_sills[0]), float(mid_sills[1]), float(mid_sills[2]), sy4],
					1.14, 1.95, MSP_GLASS, 0.06)
			kit_panes(cols, [sy5], 1.12, 1.75, MSP_GLASS, 0.06)


## Builds one monumental stone entrance portal at the foot of Ministerstwo Sprawiedliwości's
## projecting avenue pavilions: granite steps, projecting stone surround piers and cornice hood,
## double wooden entrance door with arched head, and warm night lamps (M_LAMP / M_PAVILION).
func _ms_portal(cu: float, g: float) -> void:
	var keep := _mode
	_mode = M_STONE
	# Three entrance steps standing outside the plinth.
	for k in 3:
		var sd := 1.85 - float(k) * 0.42
		var y0 := g - 0.35 if k == 0 else g + float(k) * 0.25
		_kbox(cu - 2.35, cu + 2.35, 0.14, 0.14 + sd, y0, g + float(k + 1) * 0.25, MSP_PLINTH.lightened(0.05))
	# Projecting stone portal surround (piers + heavy cornice hood).
	_kbox(cu - 2.05, cu - 1.25, 0.02, 0.44, g + 0.75, g + 4.05, MSP_TRIM)
	_kbox(cu + 1.25, cu + 2.05, 0.02, 0.44, g + 0.75, g + 4.05, MSP_TRIM)
	_kbox(cu - 2.25, cu + 2.25, 0.02, 0.62, g + 4.05, g + 4.55, MSP_TRIM)
	kit_face(0.16)
	kit_door(cu, g + 0.75, 3.15, 1.05, MSP_TRIM, MSP_DOOR, true)
	# Warm glowing portal transom and flanking stone lanterns at night.
	_kbox(cu - 0.85, cu + 0.85, 0.22, 0.27, g + 3.10, g + 3.65, MSP_LAMP, M_PAVILION)
	for s: float in [-1.0, 1.0]:
		_lbox(cu + s * 1.65, 0.50, 0.11, 0.09, g + 2.95, g + 3.35, MSP_LAMP, M_LAMP, MSP_LAMP)
	kit_face(0.0)
	_mode = keep


## Builds Ministerstwo Sprawiedliwości's steep grey metal mansard roofs (#7c8186) with dormers
## (`kit_dormer`), the two raised avenue pavilion tower caps (to 25.8 m), the broad south-east
## corner barrel/curved roof cap, and the angled SW corner wing mansard (3D Tiles top & orbits).
func _ms_roof(g: float, lo: Vector2, hi: Vector2, pav_vs: Array[Vector2], sw_edge: Array) -> void:
	_mode = M_STONE
	var eave := g + MSP_ATTIC_TOP
	var mans_top := eave + MSP_MANSARD_H
	var main_u1 := hi.x - 1.65
	var main_u0 := main_u1 - 13.4
	var main_v0 := lo.y + 0.35
	var main_v1 := hi.y - 12.2
	# 1. Main N-S block steep grey metal mansard (steep lower slope 3.0 m + shallow upper cap 0.6 m).
	var m_base := _urect(main_u0, main_u1, main_v0, main_v1)
	var m_mid := _urect(main_u0 + 1.45, main_u1 - 1.45, main_v0 + 1.45, main_v1 - 1.45)
	var m_top := _urect(main_u0 + 2.60, main_u1 - 2.60, main_v0 + 2.60, main_v1 - 2.60)
	_frustum(m_base, eave, m_mid, eave + 3.0, MSP_ROOF)
	_frustum(m_mid, eave + 3.0, m_top, mans_top, MSP_ROOF.lightened(0.06), MSP_ROOF.darkened(0.06))
	# Dormers (`kit_dormer`) along the East avenue mansard slope, positioned between the pavilions.
	var d_slope_y := eave + 0.95
	if pav_vs.size() >= 2:
		var p0: Vector2 = pav_vs[0]
		var p1: Vector2 = pav_vs[1]
		var east_spans := [
			[main_v0 + 2.0, p0.x - 2.0, 1],
			[p0.y + 2.5, p1.x - 2.5, 3],
			[p1.y + 2.5, main_v1 - 2.0, 1],
		]
		for sp: Array in east_spans:
			var sa: float = sp[0]
			var sb: float = sp[1]
			if sb > sa + 2.0:
				for dv: float in _spread(sa, sb, int(sp[2])):
					kit_dormer(_w(main_u1 - 0.55, dv), _a, d_slope_y, MSP_ROOF.lightened(0.04), MSP_TRIM, MSP_GLASS)
		for dv: float in _spread(p0.y + 3.5, p1.x - 3.5, 2):
			kit_dormer(_w(main_u0 + 0.55, dv), -_a, d_slope_y, MSP_ROOF.lightened(0.04), MSP_TRIM, MSP_GLASS)
	# 2. Two raised East avenue stair pavilions (21.4 - 23.0 m) with steep grey metal mansard caps.
	for pv: Vector2 in pav_vs:
		var pu0 := main_u1 - 3.60
		var pu1 := hi.x - 0.14
		var pv0 := pv.x + 0.14
		var pv1 := pv.y - 0.14
		var pring := _urect(pu0, pu1, pv0, pv1)
		_prism(pring, eave - 0.04, g + MSP_PAV_TOP, MSP_WALL, Color(0, 0, 0, 0), M_STONE)
		kit_ledge_ring(pring, g + MSP_PAV_TOP - 0.32, 0.32, MSP_TRIM, 0.24)
		var p_mid := _urect(pu0 + 1.05, pu1 - 1.05, pv0 + 1.05, pv1 - 1.05)
		var p_top := _urect(pu0 + 1.95, pu1 - 1.95, pv0 + 1.95, pv1 - 1.95)
		_frustum(pring, g + MSP_PAV_TOP, p_mid, g + MSP_PAV_TOP + 2.25, MSP_ROOF)
		_frustum(p_mid, g + MSP_PAV_TOP + 2.25, p_top, g + MSP_PAV_TOP + 2.80,
				MSP_ROOF.lightened(0.06), MSP_ROOF.darkened(0.06))
	# 3. Broad South-East corner pavilion roof: curved-profile grey metal roof cap (3D Tiles top).
	var su0 := hi.x - 24.0
	var su1 := main_u1 + 0.15
	var sv0 := main_v1 - 0.20
	var sv1 := hi.y - 0.45
	var s_base := _urect(su0, su1, sv0, sv1)
	var s_mid := _urect(su0 + 1.25, su1 - 1.25, sv0 + 1.60, sv1 - 1.60)
	var s_top := _urect(su0 + 2.10, su1 - 2.10, sv0 + 3.40, sv1 - 3.40)
	_frustum(s_base, eave, s_mid, eave + 2.65, MSP_ROOF)
	_frustum(s_mid, eave + 2.65, s_top, eave + 3.85, MSP_ROOF.lightened(0.08), MSP_ROOF.darkened(0.04))
	for du: float in _spread(su0 + 3.0, su1 - 3.0, 2):
		kit_dormer(_w(du, sv1 - 0.55), _b, eave + 0.85, MSP_ROOF.lightened(0.04), MSP_TRIM, MSP_GLASS)
	# 4. Angled SW corner wing steep mansard roof derived directly from the SW street edge.
	if sw_edge.size() == 3:
		var sa: Vector2 = sw_edge[0]
		var sb: Vector2 = sw_edge[1]
		var sout: Vector2 = sw_edge[2]
		var sw_len := sa.distance_to(sb)
		var keep_o := _o
		var keep_a := _a
		var keep_b := _b
		_o = (sa + sb) * 0.5 - sout * 4.4
		_a = (sb - sa) / sw_len
		_b = sout
		var h_u := sw_len * 0.34
		var h_v := 3.8
		var sw_base := _rect(0.0, 0.0, h_u, h_v)
		var sw_mid := _rect(0.0, 0.0, h_u - 1.2, h_v - 1.2)
		var sw_top := _rect(0.0, 0.0, h_u - 2.2, h_v - 2.2)
		_frustum(sw_base, eave, sw_mid, eave + 2.80, MSP_ROOF)
		_frustum(sw_mid, eave + 2.80, sw_top, eave + 3.40, MSP_ROOF.lightened(0.06), MSP_ROOF.darkened(0.06))
		for du: float in _spread(-h_u + 2.2, h_u - 2.2, 2):
			kit_dormer(_w(du, h_v - 0.55), sout, eave + 0.85, MSP_ROOF.lightened(0.04), MSP_TRIM, MSP_GLASS)
		_o = keep_o
		_a = keep_a
		_b = keep_b


# --- Pomnik Wincentego Witosa (al. Ujazdowskie / Wiejska) -------------------------------------

## Pomnik Wincentego Witosa (Marian Konieczny, 1998) on the granite square at al. Ujazdowskie and
## Wiejska (spec docs/landmarks/specs/pomnik_witosa.md). The 3D Tiles top-down and orbit views set
## the layout: the figure faces NNW toward Plac Trzech Krzyży (matching the square's north kerb and
## the front steps), with the wide flight of low granite steps across the front, the long granite
## hedge trough along the west flank of the steps and terrace, the rear hedge trough behind the
## statue, a low granite cheek curb on the east side and two low planter strips flanking the plinth.
const WI_AT := Vector2(-28.8, 697.78)
const WI_FWD := Vector2(-0.1830, -0.9831)  # NNW toward Plac Trzech Krzyży (yaw 0.184)
const WI_BRONZE := Color("#3a3a34")
const WI_GRANITE := Color("#cfccc4")
const WI_PAVING := Color("#bdb8ae")
const WI_HEDGE := Color("#3f5a36")
const WI_TROUGH := Color("#b5b0a6")


## Local point (u forward toward the steps, v right toward Wiejska, y absolute) in world space.
func _wi_p(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, y, p.y)


## Rotated 14.8 x 14.8 m site polygon around the pedestal, steps and troughs, aligned with WI_FWD.
func _wi_zone() -> PackedVector2Array:
	var a := WI_FWD.normalized()
	var b := Vector2(-a.y, a.x)
	return PackedVector2Array([
		WI_AT - a * 7.4 - b * 7.4,
		WI_AT + a * 7.4 - b * 7.4,
		WI_AT + a * 7.4 + b * 7.4,
		WI_AT - a * 7.4 + b * 7.4,
	])


## Registers the Wincenty Witos monument site from its constant footprint.
func _find_witos() -> void:
	_add_site("witos", [_wi_zone()])


## Builds the Wincenty Witos monument: paved terrace with wide front steps, two hedges in granite
## troughs, tapered pale granite pedestal on a stepped base, and the 3.55 m striding bronze figure
## in a long open coat topping out at 8.4 m above ground.
func _build_witos(site: Dictionary) -> void:
	var zone: PackedVector2Array = (site["zone"] as Array)[0]
	_o = WI_AT
	_a = WI_FWD.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = _ground_under(zone)
	var g := _g
	_mode = M_STONE
	_wi_square(g)
	_wi_pedestal(g)
	_wi_figure(g + 4.86)
	# Car collision on the pedestal plinth square and the two granite hedge troughs.
	_collide(_rect(0.0, 0.0, 1.35, 1.35))
	_collide(_urect(-3.80, 6.60, -7.25, -5.90))
	_collide(_urect(-7.20, -5.70, -5.90, 6.38))


## Elevated monument terrace, the wide three-step granite flight in front, the east cheek curb,
## the two granite hedge troughs (west flank and rear backdrop) and flanking pedestal planters.
func _wi_square(g: float) -> void:
	var riser := WI_PAVING.darkened(0.14)
	var tread := WI_PAVING.lightened(0.05)
	# Upper granite terrace flush to the rear trough, with three wide 0.15 m front steps.
	_ubox(-5.70, 4.80, -5.90, 5.90, g - 0.30, g + 0.45, riser, M_STONE, tread)
	_ubox(4.80, 5.40, -5.90, 5.90, g - 0.30, g + 0.30, riser, M_STONE, tread)
	_ubox(5.40, 6.00, -5.90, 5.90, g - 0.30, g + 0.15, riser, M_STONE, WI_PAVING.lightened(0.03))
	_ubox(6.00, 6.60, -5.90, 5.90, g - 0.30, g + 0.05, riser, M_STONE, WI_PAVING.lightened(0.02))
	# Low granite cheek curb bordering the east side of the steps and terrace (3D Tiles).
	_ubox(-5.70, 6.60, 5.90, 6.38, g - 0.30, g + 0.56, WI_TROUGH.darkened(0.05), M_STONE, WI_TROUGH.lightened(0.06))
	# West flanking hedge trough alongside the steps and terrace, and rear hedge trough behind.
	_wi_trough(-3.80, 6.60, -7.25, -5.90, g, 0.52, 1.14)
	_wi_trough(-7.20, -5.70, -5.90, 6.38, g, 0.54, 1.28)
	# Two short low granite planters flanking the pedestal base (visible in 3D Tiles and Street View).
	for side: float in [-1.0, 1.0]:
		var vc := side * 3.35
		_lbox(0.0, vc, 1.70, 0.34, g + 0.45, g + 0.78, WI_TROUGH.lightened(0.02), M_STONE, WI_TROUGH.lightened(0.07))
		_frustum(_rect(0.0, vc, 1.58, 0.25), g + 0.78, _rect(0.0, vc, 1.50, 0.20), g + 0.94,
				WI_HEDGE, WI_HEDGE.lightened(0.07))


## One low granite trough with a slightly proud coping rim and a trimmed dark-green hedge inside.
func _wi_trough(u0: float, u1: float, v0: float, v1: float, g: float, wall_h: float, hedge_h: float) -> void:
	_ubox(u0, u1, v0, v1, g - 0.30, g + wall_h, WI_TROUGH.darkened(0.04), M_STONE, WI_TROUGH.lightened(0.02))
	_ubox(u0 - 0.03, u1 + 0.03, v0 - 0.03, v1 + 0.03, g + wall_h, g + wall_h + 0.08,
			WI_TROUGH.lightened(0.03), M_STONE, WI_TROUGH.lightened(0.08))
	var h0 := _urect(u0 + 0.16, u1 - 0.16, v0 + 0.16, v1 - 0.16)
	var h1 := _urect(u0 + 0.24, u1 - 0.24, v0 + 0.24, v1 - 0.24)
	_frustum(h0, g + wall_h + 0.08, h1, g + hedge_h, WI_HEDGE, WI_HEDGE.lightened(0.06))


## Two-step granite base, square plinth block, tall slightly tapered granite pedestal, crisp cap
## and thin dark bronze footplate under the figure's boots (top at g + 4.86 m).
func _wi_pedestal(g: float) -> void:
	var top_col := WI_GRANITE.lightened(0.06)
	_lbox(0.0, 0.0, 2.20, 2.20, g + 0.45, g + 0.69, WI_GRANITE.darkened(0.04), M_STONE, top_col)
	_lbox(0.0, 0.0, 1.80, 1.80, g + 0.69, g + 0.93, WI_GRANITE.darkened(0.03), M_STONE, top_col)
	_lbox(0.0, 0.0, 1.36, 1.38, g + 0.93, g + 1.38, WI_GRANITE.darkened(0.06), M_STONE, top_col)
	_frustum(_rect(0.0, 0.0, 1.02, 1.12), g + 1.38, _rect(0.0, 0.0, 0.88, 0.98), g + 4.66,
			WI_GRANITE, top_col)
	# Subtle bevelled cap slab matching Street View's crisp flat granite top.
	_frustum(_rect(0.0, 0.0, 0.88, 0.98), g + 4.66, _rect(0.0, 0.0, 0.84, 0.94), g + 4.76,
			WI_GRANITE.lightened(0.03), WI_GRANITE.lightened(0.08))
	_lbox(0.0, 0.0, 0.62, 0.58, g + 4.76, g + 4.86, WI_BRONZE.darkened(0.10), M_STONE, WI_BRONZE.darkened(0.05))


## Striding dark bronze figure of Wincenty Witos (3.54 m tall, y0 = g + 4.86 to g + 8.40 m):
## legs apart in stride, long open coat draped over sloping shoulders and flaring backward past
## the knees, left arm raised across the chest at the lapel, right arm slightly forward, head up.
func _wi_figure(y0: float) -> void:
	var bz := WI_BRONZE
	var bz_in := bz.darkened(0.14)
	var bz_hi := bz.lightened(0.10)
	# Boots and striding legs (left leg forward, right leg trailing back).
	_lbox(0.28, -0.22, 0.22, 0.13, y0, y0 + 0.16, bz_in, M_STONE, bz)
	_lbox(-0.22, 0.20, 0.22, 0.13, y0, y0 + 0.16, bz_in, M_STONE, bz)
	_beam(_wi_p(0.24, -0.22, y0 + 0.14), _wi_p(0.16, -0.20, y0 + 0.86), 0.21, bz)
	_beam(_wi_p(0.16, -0.20, y0 + 0.86), _wi_p(0.05, -0.18, y0 + 1.50), 0.25, bz)
	_beam(_wi_p(-0.20, 0.20, y0 + 0.14), _wi_p(-0.14, 0.20, y0 + 0.86), 0.21, bz)
	_beam(_wi_p(-0.14, 0.20, y0 + 0.86), _wi_p(-0.04, 0.18, y0 + 1.50), 0.25, bz)
	# Inner suit torso visible through the open front of the coat.
	_frustum(_rect(0.04, 0.0, 0.23, 0.29), y0 + 1.18, _rect(0.08, 0.0, 0.25, 0.34), y0 + 2.00, bz_in, bz_in)
	_frustum(_rect(0.08, 0.0, 0.25, 0.34), y0 + 2.00, _rect(0.09, 0.0, 0.22, 0.38), y0 + 2.74, bz_in, bz)
	# Long open overcoat sweeping back and flaring out past the knees, tapering cleanly to shoulders.
	_frustum(_urect(-0.68, -0.06, -0.54, 0.54), y0 + 0.72,
			_urect(-0.30, 0.00, -0.44, 0.44), y0 + 2.66, bz, bz_hi)
	_frustum(_urect(-0.42, 0.24, -0.58, -0.26), y0 + 0.82,
			_urect(-0.22, 0.18, -0.46, -0.22), y0 + 2.66, bz.lightened(0.05), bz_hi)
	_frustum(_urect(-0.44, 0.18, 0.26, 0.56), y0 + 0.80,
			_urect(-0.22, 0.16, 0.22, 0.46), y0 + 2.66, bz.darkened(0.04), bz_hi)
	# Sloping shoulder cape yoke tapering inward to the collar so the silhouette reads human, not boxy.
	_frustum(_rect(-0.02, 0.0, 0.30, 0.50), y0 + 2.62, _rect(0.06, 0.0, 0.20, 0.30), y0 + 2.92, bz, bz_hi)
	# Left arm bent across the chest holding the coat edge; right arm down and slightly forward.
	_beam(_wi_p(0.04, -0.42, y0 + 2.62), _wi_p(0.16, -0.46, y0 + 2.12), 0.16, bz.lightened(0.05))
	_beam(_wi_p(0.16, -0.46, y0 + 2.12), _wi_p(0.38, -0.10, y0 + 2.34), 0.15, bz.lightened(0.07))
	_lbox(0.40, -0.06, 0.09, 0.08, y0 + 2.27, y0 + 2.41, bz_hi, M_STONE, bz_hi)
	_beam(_wi_p(0.02, 0.42, y0 + 2.62), _wi_p(0.06, 0.46, y0 + 2.04), 0.16, bz)
	_beam(_wi_p(0.06, 0.46, y0 + 2.04), _wi_p(0.38, 0.32, y0 + 1.84), 0.15, bz.lightened(0.04))
	_lbox(0.41, 0.31, 0.09, 0.08, y0 + 1.77, y0 + 1.91, bz_hi, M_STONE, bz_hi)
	# Neck and upright sculpted head with brow/chin forward (tops out at y0 + 3.54 = g + 8.40 m).
	_prism(_circle(_w(0.09, 0.0), 0.15, 6), y0 + 2.86, y0 + 3.04, bz_in, bz_in, M_STONE, M_STONE)
	var head_c := _w(0.14, 0.0)
	_frustum(_circle(head_c, 0.23, 8), y0 + 3.02, _circle(head_c, 0.22, 8), y0 + 3.42, bz.lightened(0.04))
	_frustum(_circle(head_c, 0.22, 8), y0 + 3.42, _circle(head_c, 0.11, 8), y0 + 3.54, bz_hi, bz_hi)


# --- Wiejska row: Kancelaria Senatu, Wolf Nullo, Karskich, Lindelfelda (wiejska_row.md) ----------

const KSE_NAME := "Kancelaria Senatu"
const KSE_WALL := Color("#e4dcc8")          # pale cream stone render (Street View Frascati 2)
const KSE_BASE := Color("#d4cab4")          # darker rusticated cream ground floor
const KSE_PLINTH := Color("#7c7870")        # dark grey granite plinth (>20% darker than wall)
const KSE_TRIM := Color("#c6baa0")          # warm sandstone string courses, pilasters and cornice (>12% darker than wall)
const KSE_FRAME := Color("#f4f2ec")         # crisp bright white-cream casement frames
const KSE_ROOF_HIP := Color("#6c7876")      # grey-green hipped metal roof (3D Tiles top & h045)
const KSE_ROOF_FLAT := Color("#8a8d90")     # flat grey inner roof membrane
const KSE_DOOR := Color("#826142")          # glazed timber entrance door
const KSE_GLOW := Color("#e6cf98")          # warm lit entrance glass (M_PAVILION)
const KSE_GLASS: Array[Color] = [
	Color("#2e3a46"), Color("#384654"), Color("#26323d"), Color("#445463"),
]
const KSE_GROUND_H := 4.2
const KSE_MID_H := 11.0
const KSE_CORNICE_H := 17.5
const KSE_ATTIC_H := 21.0
const KSE_HIP_TOP := 23.0
const KSE_PAV_TOP := 24.6

const WNL_NAME := "Wolf Nullo"
const WNL_WALL := Color("#d9d2c2")          # pale travertine cladding (Street View Nullo 2)
const WNL_BRONZE := Color("#4c4640")        # dark bronze accent bay, ribbon bands and east wing (readable in shade)
const WNL_FRAME := Color("#2c2824")         # deep dark bronze casement frames
const WNL_PLINTH := Color("#7d7870")        # dark stone base band
const WNL_ROOF := Color("#74797e")          # flat grey roof membrane (3D Tiles top)
const WNL_HEDGE := Color("#3a5230")         # low trimmed garden hedge along the south edge
const WNL_GLOW := Color("#e8d4a0")          # warm lobby and glazed bay interior glow (M_PAVILION)
const WNL_GLASS: Array[Color] = [
	Color("#354858"), Color("#415666"), Color("#2d3f4e"), Color("#4c6374"),
]
const WNL_GROUND_H := 3.5
const WNL_BOX_H := 3.0
const WNL_BAY_Y0 := 2.6
const WNL_BAY_Y1 := 12.6
const WNL_MAIN_H := 15.2
const WNL_PENT_H := 17.8

const KAR_NAME := "Kamienica Karskich"
const KAR_WALL := Color("#ecebe6")          # white-grey neo-renaissance render (Street View Wiejska 19)
const KAR_BASE := Color("#dad7cf")          # rusticated light grey ground floor
const KAR_PLINTH := Color("#8e8c86")        # grey stone plinth and balcony slabs
const KAR_HOOD := Color("#c2beb4")          # warm grey window hoods (>12% darker than wall so they read)
const KAR_FRAME := Color("#f7f7f4")         # bright white window frames
const KAR_ROOF := Color("#98a0a6")          # silver-grey zinc mansard roof (3D Tiles top & h225)
const KAR_ROOF_DARK := Color("#6e7378")     # courtyard deck and ridge cap
const KAR_GLOW := Color("#e6cf98")          # warm arched gate vestibule glow (M_PAVILION)
const KAR_GLASS: Array[Color] = [
	Color("#2c3640"), Color("#36424e"), Color("#252e37"), Color("#404e5c"),
]
const KAR_GROUND_H := 4.8
const KAR_MID_H := 12.2
const KAR_EAVE_H := 19.6
const KAR_MANSARD_H := 23.6
const KAR_BACK_H := 24.4

const LIN_NAME := "Kamienica Jakuba Lindelfelda"
const LIN_WALL := Color("#e8dcc0")          # cream eclectic plaster (Street View Al. Ujazdowskie 22)
const LIN_PLINTH := Color("#b8ad98")        # darker warm stone ground plinth (>15% darker than wall)
const LIN_TRIM := Color("#d0c3a6")          # window hoods, pilasters and string courses
const LIN_FRAME := Color("#f5f2ea")         # crisp off-white window frames
const LIN_ROOF := Color("#5c6166")          # dark charcoal-grey pitched roof (3D Tiles top & face090)
const LIN_BRICK := Color("#9a5a44")         # exposed brick section on the south party wall (face000)
const LIN_SHOP_GLOW := Color("#5d6870")     # dark shop glass by day, warm night glow via M_PAVILION
const LIN_GLASS: Array[Color] = [
	Color("#2d3842"), Color("#384552"), Color("#263039"), Color("#435260"),
]
const LIN_GROUND_H := 4.5
const LIN_MID_H := 12.0
const LIN_EAVE_H := 19.5
const LIN_ROOF_MAIN := 23.5
const LIN_ROOF_WING := 22.5


## Finds a Wiejska-row landmark by OSM name, offsets its zone 0.5 m outward, and logs its main fronts (wiejska_row.md).
func _wjr_find(key: String, osm_name: String, include_centre := false) -> Dictionary:
	var raw := _landmark(osm_name)
	if raw.size() < 3:
		push_error("%s: landmark outline '%s' is missing from centrum.json" % [key, osm_name])
		return {}
	var zone := _largest(Geometry2D.offset_polygon(raw, 0.5, Geometry2D.JOIN_MITER))
	if zone.size() < 3:
		zone = raw
	var zones: Array = [zone]
	if include_centre:
		zones.append(_square(_centre(raw), 1.5))
	_add_site(key, zones)
	if not sites.is_empty() and sites[-1]["key"] == key:
		sites[-1]["raw"] = raw
		_wjr_log_fronts(key, raw)
		return sites[-1]
	return {}


## Prints the major edges and outward normals of a Wiejska-row outline once during site discovery (wiejska_row.md).
func _wjr_log_fronts(key: String, raw: PackedVector2Array) -> void:
	var ring := kit_ccw(_simplify(raw, 0.45))
	var summary: Array[String] = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln >= 8.0:
			var o := _out(ring, a, b)
			summary.append("%.1fm@(%.2f,%.2f)" % [ln, o.x, o.y])
	print("wiejska_row: %s (%d pts -> %d clean) fronts: %s" % [key, raw.size(), ring.size(), ", ".join(summary)])


## Simplifies an outline via Douglas-Peucker (common.gd `_simplify`) and winds it CCW via `kit_ccw` (wiejska_row.md).
func _wjr_clean_ring(raw: PackedVector2Array, tol: float) -> PackedVector2Array:
	return kit_ccw(_simplify(raw, tol))


## Returns one of four close glass tones by a stable hash of bay and floor (facade-kit.md section 9).
func _wjr_glass(tones: Array[Color], bay: int, floor_i: int) -> Color:
	return tones[(bay * 7 + floor_i * 3) % tones.size()]


## Draws rustication grooves via kit_bands strictly on wall piers outside the opening spans in `skips` (wiejska_row.md).
func _wjr_rusticate_piers(u0: float, u1: float, skips: Array[Vector2], y0: float, y1: float,
		step: float, col: Color) -> void:
	var ordered := skips.duplicate()
	ordered.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var cur := u0
	for s: Vector2 in ordered:
		if s.x - cur > 0.45:
			kit_bands(cur, s.x, y0, y1, step, col)
		cur = maxf(cur, s.y)
	if u1 - cur > 0.45:
		kit_bands(cur, u1, y0, y1, step, col)


# --- 1. Kancelaria Senatu (docs/landmarks/specs/wiejska_row.md) -----------------------------------

## Finds Kancelaria Senatu's L-shaped outline, covers its centroid and marks photo front b7864 replaced (wiejska_row.md).
func _find_kancelaria_senatu() -> void:
	var s := _wjr_find("kancelaria_senatu", KSE_NAME, true)
	if not s.is_empty():
		s["replaces_photo_front"] = "b7864"


## Builds Kancelaria Senatu: 1930s cream stone L-block with rusticated base, corner pavilion and hipped roof (wiejska_row.md).
func _build_kancelaria_senatu(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _wjr_clean_ring(raw, 0.55)
	var nw_i := _edge_facing(ring, Vector2(-0.86, -0.51).normalized(), 20.0)
	var sw_i := _edge_facing(ring, Vector2(-0.79, 0.62).normalized(), 12.0)
	var s_i := _edge_facing(ring, Vector2(0.13, 0.99).normalized(), 20.0)
	var n_i := _edge_facing(ring, Vector2(0.51, -0.86).normalized(), 10.0)
	var e_i := _edge_facing(ring, Vector2(0.99, -0.13).normalized(), 10.0)
	if nw_i < 0 or sw_i < 0 or s_i < 0:
		push_error("kancelaria_senatu: could not identify NW/SW/S street edges from outline")
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Banded cream stone body: rusticated ground (0-4.2), lower shaft (4.2-11.0), upper shaft (11.0-17.5).
	_prism(ring, g - 0.5, g + KSE_GROUND_H, KSE_BASE, none, M_STONE)
	_prism(ring, g + KSE_GROUND_H, g + KSE_MID_H, KSE_WALL, none, M_STONE)
	_prism(ring, g + KSE_MID_H, g + KSE_CORNICE_H, KSE_WALL.lightened(0.03), KSE_ROOF_FLAT, M_STONE, M_STONE)
	kit_ledge_ring(ring, g - 0.4, 0.95, KSE_PLINTH, 0.08)
	kit_ledge_ring(ring, g + KSE_GROUND_H - 0.14, 0.28, KSE_TRIM, 0.12)
	kit_ledge_ring(ring, g + KSE_MID_H - 0.10, 0.20, KSE_TRIM, 0.10)
	kit_cornice_ring(ring, g + KSE_CORNICE_H - 0.35, KSE_TRIM, 0.35, 0.38)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		if ln < 3.0 or i == e_i:
			continue
		var out := _out(ring, a, b)
		if i == nw_i:
			_kse_dress_face(a, b, out, g, "nw")
		elif i == sw_i:
			_kse_dress_face(a, b, out, g, "sw")
		elif i == s_i:
			_kse_dress_face(a, b, out, g, "south")
		elif i == n_i:
			_kse_dress_face(a, b, out, g, "north")
		else:
			_kse_dress_face(a, b, out, g, "court")
	_kse_attic_and_roof(ring, nw_i, sw_i, s_i, g)
	_collide(raw)
	_mode = M_STONE


## Dresses one face of Kancelaria Senatu using kit_rhythm and kit_casement with four-tone varied glass (wiejska_row.md).
func _kse_dress_face(a: Vector2, b: Vector2, out: Vector2, g: float, kind: String) -> void:
	var w := kit_front_out(a, b, out)
	var upper_sills := [g + 4.95, g + 8.15, g + 11.45, g + 14.35]
	var upper_h := [2.05, 1.95, 1.90, 1.65]
	if kind == "court":
		var bays := maxi(1, roundi((w - 1.6) / 3.4))
		var cols := _spread(1.0 if w >= 3.8 else w * 0.5, w - 1.0 if w >= 3.8 else w * 0.5, bays)
		kit_panes(cols, [g + 1.35, upper_sills[0], upper_sills[1], upper_sills[2], upper_sills[3]],
				1.10, 1.75, KSE_GLASS[0], 0.06)
		return
	var rhythm: Array = [1, 1, 1, 1, 1, 1.35, 1, 1]
	if kind == "sw":
		rhythm = [1.1, 1, 1, 1, 1.1]
	elif kind == "south":
		rhythm = [1, 1, 1.25, 1, 1, 1, 1, 1]
	elif kind == "north":
		rhythm = [-0.35, 1, 1, 1, -0.35]
	var cols := kit_rhythm(1.1, w - 1.1, rhythm)
	var door_bay := 5 if kind == "nw" else -1
	# Ground floor: rusticated stone piers, grilled windows, and arched glazed timber entrance on Frascati.
	var skips: Array[Vector2] = []
	for k in cols.size():
		var cu := cols[k]
		if k == door_bay:
			kit_door(cu, g + 0.15, 3.25, 0.92, KSE_TRIM, KSE_DOOR, true)
			_kquad(cu - 0.72, cu + 0.72, g + 0.45, g + 2.45, 0.10, KSE_GLOW, M_PAVILION)
			kit_ledge(cu - 1.35, cu + 1.35, g + 3.65, 0.20, KSE_TRIM, 0.55)
			skips.append(Vector2(cu - 1.30, cu + 1.30))
		else:
			kit_casement(cu, g + 1.15, 2.20, 0.56, KSE_FRAME, _wjr_glass(KSE_GLASS, k, 0), Bars.GRID, true)
			skips.append(Vector2(cu - 0.85, cu + 0.85))
	_wjr_rusticate_piers(0.18, w - 0.18, skips, g + 0.95, g + KSE_GROUND_H - 0.55, 0.85, KSE_BASE)
	kit_shade(0.05, w - 0.05, g + KSE_GROUND_H - 0.16, 0.28, KSE_BASE)
	# Upper four office storeys: crisp bright casements, stair bay wider on NW, giant pilasters on SW corner.
	for fl in upper_sills.size():
		var sy: float = upper_sills[fl]
		var wh: float = upper_h[fl]
		for k in cols.size():
			var is_stair := (k == door_bay)
			var hw := 0.76 if is_stair else 0.54
			var bar_style := Bars.THIRDS if is_stair else (Bars.MULLION if fl == 3 else Bars.CROSS)
			kit_casement(cols[k], sy, wh, hw, KSE_FRAME, _wjr_glass(KSE_GLASS, k, fl + 1), bar_style, true)
	if kind == "sw":
		for k in cols.size() - 1:
			var pu := (cols[k] + cols[k + 1]) * 0.5
			kit_pilaster(pu, g + KSE_GROUND_H + 0.18, g + KSE_CORNICE_H - 0.80, KSE_TRIM, 0.48, 0.14)
		kit_pilaster(0.45, g + KSE_GROUND_H + 0.18, g + KSE_CORNICE_H - 0.80, KSE_TRIM, 0.52, 0.14)
		kit_pilaster(w - 0.45, g + KSE_GROUND_H + 0.18, g + KSE_CORNICE_H - 0.80, KSE_TRIM, 0.52, 0.14)
		kit_attic(0.35, w - 0.35, g + KSE_CORNICE_H, KSE_TRIM, 0.95, Attic.BALUSTRADE)
	kit_shade(0.05, w - 0.05, g + KSE_CORNICE_H - 0.78, 0.42, KSE_WALL.lightened(0.03))


## Builds Kancelaria Senatu's set-back 5th attic storey (17.5-21.0 m), grey-green perimeter hipped roofs and corner pavilion cap (wiejska_row.md).
func _kse_attic_and_roof(ring: PackedVector2Array, nw_i: int, sw_i: int, s_i: int, g: float) -> void:
	_mode = M_STONE
	var attic := _grown(ring, -0.85)
	if attic.size() >= 3:
		attic = kit_ccw(attic)
		_prism(attic, g + KSE_CORNICE_H, g + KSE_ATTIC_H, KSE_WALL.lightened(0.05), KSE_ROOF_FLAT, M_STONE, M_STONE)
		kit_ledge_ring(attic, g + KSE_ATTIC_H - 0.24, 0.24, KSE_TRIM, 0.16)
		for i in attic.size():
			var a := attic[i]
			var b := attic[(i + 1) % attic.size()]
			var ln := a.distance_to(b)
			if ln < 6.0:
				continue
			var out := _out(attic, a, b)
			if out.dot(Vector2(0.99, -0.13)) > 0.85:
				continue
			var w := kit_front_out(a, b, out)
			var bays := clampi(roundi((w - 2.0) / 3.2), 2, 7)
			var cols := _spread(1.1, w - 1.1, bays)
			for k in cols.size():
				kit_casement(cols[k], g + KSE_CORNICE_H + 0.85, 1.45, 0.48, KSE_FRAME,
						_wjr_glass(KSE_GLASS, k, 5), Bars.MULLION, false)
	# Perimeter grey-green hipped metal roofs over the NW wing, South wing, and raised SW corner pavilion.
	var wings: Array = [
		[nw_i, 9.2, KSE_HIP_TOP - KSE_ATTIC_H, 0.9],
		[s_i, 9.2, KSE_HIP_TOP - KSE_ATTIC_H - 0.08, 0.9],
		[sw_i, 11.4, KSE_PAV_TOP - KSE_ATTIC_H, 0.8],
	]
	for spec: Array in wings:
		var idx: int = spec[0]
		var depth: float = spec[1]
		var rise: float = spec[2]
		var trim_end: float = spec[3]
		var a := ring[idx]
		var b := ring[(idx + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var u0 := trim_end
		var u1 := w - trim_end
		if u1 > u0 + 4.0:
			_hip((u0 + u1) * 0.5, -0.95 - depth * 0.5, (u1 - u0) * 0.5, depth * 0.5,
					g + KSE_ATTIC_H, rise, KSE_ROOF_HIP)
	# Low rooftop penthouse / HVAC enclosure tucked inside the L-bend (3D Tiles top view).
	var sw_a := ring[sw_i]
	var sw_b := ring[(sw_i + 1) % ring.size()]
	var sw_w := kit_front_out(sw_a, sw_b, _out(ring, sw_a, sw_b))
	var plant := _urect(sw_w * 0.25, sw_w * 0.75, -13.2, -9.2)
	_prism(plant, g + KSE_ATTIC_H, g + KSE_ATTIC_H + 1.85, KSE_WALL.darkened(0.06), KSE_ROOF_FLAT, M_STONE, M_STONE)


# --- 2. Wolf Nullo (docs/landmarks/specs/wiejska_row.md) ------------------------------------------

## Finds Wolf Nullo's OSM outline and registers the `wolf_nullo` site (wiejska_row.md).
func _find_wolf_nullo() -> void:
	_wjr_find("wolf_nullo", WNL_NAME)


## Builds Wolf Nullo: travertine apartment villa with west garden boxes, cantilevered dark-bronze bay and penthouse (wiejska_row.md).
func _build_wolf_nullo(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := kit_ccw(raw)
	var s_i := _edge_facing(ring, Vector2(0.08, 1.0).normalized(), 8.0)
	if s_i < 0:
		push_error("wolf_nullo: could not identify south street edge from outline")
		return
	var sa := ring[s_i]
	var sb := ring[(s_i + 1) % ring.size()]
	var s_out := _out(ring, sa, sb)
	var s_len := kit_front_out(sa, sb, s_out)
	# Establish building-aligned frame: _o = south-west corner, _a = east along south front, _b = north along slab.
	var base_o := _o
	var base_a := _a
	var base_b := -_b
	_o = base_o
	_a = base_a
	_b = base_b
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Main four-storey travertine slab (u = 0..s_len, v = 0..hi.y-0.5, height 0-15.2 m), banded per floor.
	var slab_v1 := hi.y - 0.4
	var slab := _urect(0.0, s_len, 0.0, slab_v1)
	_prism(slab, g - 0.5, g + WNL_GROUND_H, WNL_WALL.darkened(0.04), none, M_STONE)
	_prism(slab, g + WNL_GROUND_H, g + 7.4, WNL_WALL, none, M_STONE)
	_prism(slab, g + 7.4, g + 11.3, WNL_WALL.lightened(0.02), none, M_STONE)
	_prism(slab, g + 11.3, g + WNL_MAIN_H, WNL_WALL, WNL_ROOF, M_STONE, M_STONE)
	kit_ledge_ring(slab, g - 0.4, 0.65, WNL_PLINTH, 0.08)
	kit_ledge_ring(slab, g + WNL_MAIN_H - 0.24, 0.34, WNL_BRONZE, 0.14)
	# Four 1-storey west garden boxes matching the four teeth of the OSM outline (LoD2 roof level 4 m).
	var box_w := maxf(-lo.x, 2.2)
	var box_spans := [[9.4, 15.1], [17.4, 23.1], [25.4, 31.1], [33.4, 39.2]]
	for sp: Array in box_spans:
		var bv0: float = sp[0]
		var bv1: float = minf(float(sp[1]), slab_v1 - 0.4)
		var bpoly := _urect(-box_w, -0.05, bv0, bv1)
		_prism(bpoly, g - 0.5, g + WNL_BOX_H, WNL_WALL.darkened(0.03), WNL_ROOF.lightened(0.08), M_STONE, M_STONE)
		kit_ledge_ring(bpoly, g + WNL_BOX_H - 0.18, 0.22, WNL_BRONZE, 0.08)
	# Dress the four faces of the main travertine slab.
	var sw_p := _w(0.0, 0.0)
	var se_p := _w(s_len, 0.0)
	var ne_p := _w(s_len, slab_v1)
	var nw_p := _w(0.0, slab_v1)
	_wnl_dress_south(sw_p, se_p, -base_b, g)
	_wnl_dress_west(nw_p, sw_p, -base_a, g)
	_wnl_dress_east_and_north(se_p, ne_p, base_a, g, false)
	_wnl_dress_east_and_north(ne_p, nw_p, base_b, g, true)
	# Restore building frame for east dark-bronze glazed bay, east flank wing, rooftop penthouse and hedge.
	_o = base_o
	_a = base_a
	_b = base_b
	var east_reach := maxf(hi.x - s_len, 3.2)
	_wnl_east_bay(s_len - 0.2, s_len + east_reach, 1.2, 10.2, g)
	# Sculpted dark-bronze east wing behind the glazed bay (LoD2 roof level 13 m), dressed with tall windows.
	var wing_v1 := minf(slab_v1 - 5.5, 31.0)
	var wing_u1 := s_len + east_reach * 0.92
	var ewing := _urect(s_len - 0.2, wing_u1, 10.2, wing_v1)
	_prism(ewing, g - 0.5, g + 13.0, WNL_BRONZE, WNL_ROOF.darkened(0.08), M_STONE, M_STONE)
	kit_ledge_ring(ewing, g + 12.82, 0.24, WNL_BRONZE.lightened(0.12), 0.10)
	var ew_w := kit_front_out(_w(wing_u1, 10.2), _w(wing_u1, wing_v1), base_a)
	kit_flat(6.0)
	var ew_cols := kit_rhythm(1.4, ew_w - 1.4, [1, 1, 1, 1, 1])
	for ly: float in [3.55, 7.25, 10.95]:
		kit_ledge(0.2, ew_w - 0.2, g + ly, 0.20, WNL_WALL.darkened(0.18), 0.12)
	for fl in 3:
		var sy := g + (1.05 if fl == 0 else (4.10 if fl == 1 else 7.80))
		for k in ew_cols.size():
			kit_casement(ew_cols[k], sy, 2.35, 0.72, WNL_FRAME, _wjr_glass(WNL_GLASS, k, fl + 1), Bars.MULLION, true)
	_o = base_o
	_a = base_a
	_b = base_b
	_wnl_penthouse_and_hedge(0.0, s_len, 0.0, slab_v1, g)
	_collide(raw)
	_mode = M_STONE


## Dresses Wolf Nullo's south street front: 5 tall narrow bays, dark bronze frames, asymmetric top floor and lit lobby (wiejska_row.md).
func _wnl_dress_south(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	kit_flat(6.0)
	var cols := kit_rhythm(0.75, w - 0.75, [1, 1, 1, 1, 1])
	# Ground floor: left 2 blind travertine recesses, right 3 dark-framed lobby openings glowing softly at night.
	for k in cols.size():
		var cu := cols[k]
		if k < 2:
			_kquad(cu - 0.54, cu + 0.54, g + 0.75, g + 3.05, 0.04, WNL_WALL.darkened(0.14))
		else:
			kit_shop_bay(cu, g + 0.50, g + 3.05, 0.54, WNL_BRONZE, WNL_GLASS[0])
			_kquad(cu - 0.46, cu + 0.46, g + 0.60, g + 2.95, 0.08, WNL_GLOW, M_PAVILION)
	# Crisp travertine horizontal string bands between the storeys on the south front.
	for ly: float in [WNL_GROUND_H - 0.14, 7.26, 11.16]:
		kit_ledge(0.04, w - 0.04, g + ly, 0.24, WNL_WALL.lightened(0.06), 0.12)
	kit_shade(0.08, w - 0.08, g + WNL_GROUND_H - 0.15, 0.24, WNL_WALL)
	# Floors 1 and 2: all five tall narrow windows in deep dark-bronze frames.
	for fl_idx in 2:
		var sy := g + (3.85 if fl_idx == 0 else 7.70)
		for k in cols.size():
			kit_casement(cols[k], sy, 2.95, 0.52, WNL_FRAME, _wjr_glass(WNL_GLASS, k, fl_idx + 1), Bars.TEE, true)
	# Floor 3: left 3 blind recessed travertine panels, right 2 tall dark-bronze windows (Street View).
	var sy3 := g + 11.60
	for k in cols.size():
		var cu := cols[k]
		if k < 3:
			_kquad(cu - 0.54, cu + 0.54, sy3, sy3 + 2.85, 0.04, WNL_WALL.darkened(0.14))
		else:
			kit_casement(cu, sy3, 2.85, 0.52, WNL_FRAME, _wjr_glass(WNL_GLASS, k, 3), Bars.TEE, true)
	kit_shade(0.08, w - 0.08, g + WNL_MAIN_H - 0.25, 0.38, WNL_WALL)


## Dresses Wolf Nullo's long west face: three continuous dark-framed glass balcony bands over the garden boxes (wiejska_row.md).
func _wnl_dress_west(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	kit_flat(6.0)
	var cols := kit_rhythm(1.2, w - 1.2, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	var floors := [g + 3.75, g + 7.55, g + 11.45]
	for fl in floors.size():
		var fy: float = floors[fl]
		kit_balcony_run(0.6, w - 0.6, fy, Rail.GLASS, PAL_GLASS_PALE, WNL_BRONZE, 0.72, WNL_WALL)
		for k in cols.size():
			kit_casement(cols[k], fy + 0.16, 2.75, 0.95, WNL_FRAME, _wjr_glass(WNL_GLASS, k, fl + 1),
					Bars.MULLION, false)
	kit_shade(0.08, w - 0.08, g + WNL_MAIN_H - 0.25, 0.35, WNL_WALL)


## Dresses Wolf Nullo's north end and exposed north-east flank with dark-bronze casements and glass balconies (wiejska_row.md).
func _wnl_dress_east_and_north(a: Vector2, b: Vector2, out: Vector2, g: float, is_north: bool) -> void:
	var w := kit_front_out(a, b, out)
	kit_flat(6.0)
	var floors := [g + 3.85, g + 7.70, g + 11.60]
	if is_north:
		var cols := kit_rhythm(0.9, w - 0.9, [1, 1, 1, 1])
		for fl in floors.size():
			for k in cols.size():
				kit_casement(cols[k], float(floors[fl]), 2.75, 0.62, WNL_FRAME,
						_wjr_glass(WNL_GLASS, k, fl + 1), Bars.MULLION, true)
		return
	# East face: windows only on the exposed north stretch past the dark-bronze east wing.
	if w > 32.0:
		var cols := kit_rhythm(31.5, w - 1.0, [1, 1, 1])
		for fl in floors.size():
			var fy: float = floors[fl]
			kit_balcony_run(31.2, w - 0.6, fy - 0.14, Rail.GLASS, PAL_GLASS_PALE, WNL_BRONZE, 0.70, WNL_WALL)
			for k in cols.size():
				kit_casement(cols[k], fy, 2.75, 0.72, WNL_FRAME, _wjr_glass(WNL_GLASS, k, fl + 1),
						Bars.MULLION, false)


## Builds Wolf Nullo's signature cantilevered dark-bronze glazed corner bay (2.6-12.6 m) on the SE flank (wiejska_row.md).
func _wnl_east_bay(u0: float, u1: float, v0: float, v1: float, g: float) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_mode = M_STONE
	var y0 := g + WNL_BAY_Y0
	var y1 := g + WNL_BAY_Y1
	# Thick dark bronze surround frame (bottom, top, east cheek, main body) welded into the slab at u0.
	_prism(_urect(u0, u1, v0, v1), y0, y1, WNL_BRONZE, WNL_ROOF.darkened(0.10), M_STONE, M_STONE)
	_prism(_urect(u0 + 0.15, u1 + 0.12, v0 - 0.35, v0 - 0.03), y0 - 0.12, y0 + 0.55, WNL_BRONZE.darkened(0.08), WNL_BRONZE, M_STONE, M_STONE)
	_prism(_urect(u0 + 0.15, u1 + 0.12, v0 - 0.35, v0 - 0.03), y1 - 0.55, y1 + 0.12, WNL_BRONZE.darkened(0.08), WNL_BRONZE, M_STONE, M_STONE)
	# Huge south-facing glazed window inside the dark bronze frame, glowing softly at night.
	var sw := _w(u0 + 0.35, v0)
	var se := _w(u1 - 0.20, v0)
	var bw := kit_front_out(sw, se, -keep_b)
	_kquad(0.18, bw - 0.18, y0 + 0.60, y1 - 0.60, 0.05, WNL_GLASS[1], M_PAVILION)
	_kquad(0.18, bw - 0.18, (y0 + y1) * 0.5 - 0.06, (y0 + y1) * 0.5 + 0.06, 0.08, WNL_FRAME)
	_kquad(bw * 0.5 - 0.04, bw * 0.5 + 0.04, y0 + 0.60, y1 - 0.60, 0.08, WNL_FRAME)
	_o = keep_o
	_a = keep_a
	_b = keep_b


## Builds Wolf Nullo's set-back 5th-storey penthouse spine (15.2-17.8 m), skylight and low front hedge/fence (wiejska_row.md).
func _wnl_penthouse_and_hedge(u0: float, u1: float, v0: float, v1: float, g: float) -> void:
	var keep_o := _o
	var keep_a := _a
	var keep_b := _b
	_mode = M_STONE
	var cu := (u0 + u1) * 0.5
	var pu0 := cu - 2.9
	var pu1 := cu + 2.9
	var pv0 := v0 + 9.0
	var pv1 := v1 - 3.0
	if pv1 > pv0 + 6.0:
		var pent := _urect(pu0, pu1, pv0, pv1)
		_prism(pent, g + WNL_MAIN_H, g + WNL_PENT_H, WNL_WALL.darkened(0.06), WNL_ROOF.lightened(0.06), M_STONE, M_STONE)
		kit_ledge_ring(pent, g + WNL_PENT_H - 0.20, 0.24, WNL_BRONZE, 0.10)
		var pa := _w(pu0, pv1)
		var pb := _w(pu0, pv0)
		var pw := kit_front_out(pa, pb, -keep_a)
		kit_panes(_spread(1.4, pw - 1.4, 7), [g + WNL_MAIN_H + 0.55], 1.85, 1.55, WNL_GLASS[0], 0.05)
	_o = keep_o
	_a = keep_a
	_b = keep_b
	# Low roof skylight box near the south end (3D Tiles top view).
	_prism(_urect(cu - 1.6, cu + 1.6, v0 + 3.0, v0 + 6.2), g + WNL_MAIN_H, g + WNL_MAIN_H + 0.75,
			WNL_BRONZE, WNL_GLASS[2], M_STONE, M_STONE)
	# Low trimmed green hedge rising above a slim front metal fence along the south boundary (within 0.5 m zone).
	_prism(_urect(u0 + 0.2, u1 + 2.0, v0 - 0.36, v0 - 0.06), g - 0.2, g + 1.40, WNL_HEDGE, WNL_HEDGE.lightened(0.06), M_STONE, M_STONE)
	_prism(_urect(u0 + 0.1, u1 + 2.1, v0 - 0.48, v0 - 0.42), g - 0.2, g + 0.92, PAL_DARK_STEEL, PAL_DARK_STEEL, M_STONE, M_STONE)


# --- 3. Kamienica Karskich (docs/landmarks/specs/wiejska_row.md) ----------------------------------

## Finds Kamienica Karskich's outline, registers `karskich` and marks photo front b1436 as replaced (wiejska_row.md).
func _find_karskich() -> void:
	var s := _wjr_find("karskich", KAR_NAME)
	if not s.is_empty():
		s["replaces_photo_front"] = "b1436"


## Builds Kamienica Karskich: white-grey neo-Renaissance Wiejska 19 tenement with courtyard, hoods, balconies and mansard (wiejska_row.md).
func _build_karskich(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _wjr_clean_ring(raw, 0.55)
	var street_i := _edge_facing(ring, Vector2(0.86, -0.51).normalized(), 25.0)
	var back_i := _edge_facing(ring, Vector2(-0.99, 0.17).normalized(), 20.0)
	if street_i < 0 or back_i < 0:
		push_error("karskich: could not identify Wiejska street edge or back edge from outline")
		return
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Banded white-grey body (0-4.8 rusticated ground, 4.8-12.2 lower storeys, 12.2-19.6 upper storeys).
	_prism(ring, g - 0.5, g + KAR_GROUND_H, KAR_BASE, none, M_STONE)
	_prism(ring, g + KAR_GROUND_H, g + KAR_MID_H, KAR_WALL, none, M_STONE)
	_prism(ring, g + KAR_MID_H, g + KAR_EAVE_H, KAR_WALL.lightened(0.02), none, M_STONE)
	kit_ledge_ring(ring, g + KAR_GROUND_H - 0.14, 0.30, KAR_HOOD, 0.14)
	kit_ledge_ring(ring, g + 11.75, 0.20, KAR_HOOD, 0.10)
	var sa := ring[street_i]
	var sb := ring[(street_i + 1) % ring.size()]
	_kar_dress_wiejska(sa, sb, _out(ring, sa, sb), g)
	var ba := ring[back_i]
	var bb := ring[(back_i + 1) % ring.size()]
	_kar_dress_back(ba, bb, _out(ring, ba, bb), g)
	_kar_courtyard_and_roof(ring, street_i, back_i, g)
	_collide(raw)
	_mode = M_STONE


## Dresses Kamienica Karskich's 11-bay Wiejska 19 street front: arched ground floor, hoods, balconies and heavy cornice (wiejska_row.md).
func _kar_dress_wiejska(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	kit_flat(6.0)
	var fa := _o
	var fdir := _a
	var fout := _b
	var cols := kit_rhythm(1.1, w - 1.1, [1.2, 1, 1, 1, 1, 1.25, 1, 1, 1, 1, 1.2])
	# Ground floor: darker plinth split cleanly at the central arched gate, plus 10 round-arched windows.
	kit_ledge(0.05, cols[5] - 1.55, g - 0.4, 0.90, KAR_PLINTH, 0.10)
	kit_ledge(cols[5] + 1.55, w - 0.05, g - 0.4, 0.90, KAR_PLINTH, 0.10)
	var skips: Array[Vector2] = []
	for k in cols.size():
		var cu := cols[k]
		if k == 5:
			kit_door(cu, g + 0.08, 4.15, 1.32, KAR_WALL, PAL_IRON, true)
			_kquad(cu - 0.95, cu + 0.95, g + 0.45, g + 2.70, 0.11, KAR_GLOW, M_PAVILION)
			skips.append(Vector2(cu - 1.65, cu + 1.65))
		else:
			kit_round_window(fa + fdir * cu, fdir, fout, g + 1.15, g + 2.85, 0.56, KAR_WALL,
					_wjr_glass(KAR_GLASS, k, 0))
			skips.append(Vector2(cu - 0.92, cu + 0.92))
	_wjr_rusticate_piers(0.18, w - 0.18, skips, g + 0.95, g + 4.10, 0.85, KAR_BASE)
	kit_shade(0.05, w - 0.05, g + KAR_GROUND_H - 0.16, 0.30, KAR_BASE)
	# Four upper storeys: dressed casements, contrasting stone hoods on 1st and 2nd floors, stacked balconies (no flags).
	var sills := [g + 5.65, g + 9.25, g + 12.80, g + 16.25]
	var heights := [2.30, 2.20, 2.05, 1.65]
	var hws := [0.58, 0.56, 0.54, 0.48]
	for fl in sills.size():
		var sy: float = sills[fl]
		var wh: float = heights[fl]
		var hw: float = hws[fl]
		var bar_style := Bars.MULLION if fl == 3 else Bars.CROSS
		for k in cols.size():
			var cu := cols[k]
			kit_casement(cu, sy, wh, hw, KAR_FRAME, _wjr_glass(KAR_GLASS, k, fl + 1), bar_style, true)
			if fl == 0 or fl == 1:
				kit_ledge(cu - hw - 0.24, cu + hw + 0.24, sy + wh + 0.19, 0.22, KAR_HOOD, 0.22)
				kit_shade(cu - hw - 0.18, cu + hw + 0.18, sy + wh + 0.18, 0.10, KAR_WALL)
	# Symmetrical balconies matching Street View: 1st floor stone balustrade at bays 3 & 7, iron on 2nd & 3rd.
	for bk: int in [3, 7]:
		var cu := cols[bk]
		kit_balcony_run(cu - 1.35, cu + 1.35, float(sills[0]) - 0.18, Rail.SOLID, KAR_HOOD, KAR_PLINTH, 1.05, KAR_WALL)
		kit_balcony_run(cu - 1.20, cu + 1.20, float(sills[1]) - 0.18, Rail.SCREEN, PAL_IRON, KAR_PLINTH, 0.95, KAR_WALL)
	for bk: int in [1, 5, 9]:
		var cu := cols[bk]
		kit_balcony_run(cu - 1.15, cu + 1.15, float(sills[2]) - 0.18, Rail.SCREEN, PAL_IRON, KAR_PLINTH, 0.90, KAR_WALL)
	# Heavy main cornice with deep shadow band under it.
	kit_shade(0.05, w - 0.05, g + KAR_EAVE_H - 0.92, 0.55, KAR_WALL.lightened(0.02))
	kit_cornice(0.55, w - 0.55, g + KAR_EAVE_H - 0.50, KAR_HOOD, 0.50, 0.68)


## Dresses Kamienica Karskich's full west back face with lean kit_panes rows (wiejska_row.md).
func _kar_dress_back(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	var cols := _spread(1.5, w - 1.5, maxi(7, roundi((w - 3.0) / 3.2)))
	kit_panes(cols, [g + 1.4, g + 5.65, g + 9.25, g + 12.80, g + 16.25], 1.10, 1.85, KAR_GLASS[0], 0.06)


## Cuts Kamienica Karskich's open courtyard with 10 m inner annex and builds its silver-grey mansard strictly inside the outline (wiejska_row.md).
func _kar_courtyard_and_roof(ring: PackedVector2Array, street_i: int, back_i: int, g: float) -> void:
	var sa := ring[street_i]
	var sb := ring[(street_i + 1) % ring.size()]
	var s_out := _out(ring, sa, sb)
	var w := kit_front_out(sa, sb, s_out)
	# Frame: +u along Wiejska (0..w), +v out into Wiejska (negative v goes deep into the plot).
	var block_o := _o
	var block_a := _a
	var block_b := _b
	# Measure the safe inner courtyard strictly inside the trapezoid outline so nothing overhangs.
	var cu0 := 7.2
	var cu1 := w - 8.4
	var cv0 := -19.2
	var cv1 := -10.4
	var court := _urect(cu0, cu1, cv0, cv1)
	_mode = M_STONE
	_cap_holes(ring, [court], g + KAR_EAVE_H, KAR_ROOF_DARK)
	# Inward courtyard walls with kit_panes, paved ground and the 10 m inner annex (LoD2 roof level 10 m).
	_cap(court, g + 0.05, PAL_GREY_GRANITE)
	var annex := _urect(cu0 + 0.1, (cu0 + cu1) * 0.5, cv0 + 0.1, cv1 - 0.1)
	_prism(annex, g - 0.4, g + 10.0, KAR_BASE, KAR_ROOF_DARK, M_STONE, M_STONE)
	for i in court.size():
		var ca := court[i]
		var cb := court[(i + 1) % court.size()]
		var inward := -_out(court, ca, cb)
		var cw := kit_front_out(ca, cb, inward)
		_wall(_w(0.0, 0.0), _w(cw, 0.0), g - 0.4, g + KAR_EAVE_H, _b, KAR_BASE)
		var nb := maxi(2, roundi((cw - 1.6) / 3.4))
		kit_panes(_spread(1.0, cw - 1.0, nb), [g + 1.4, g + 5.65, g + 9.25, g + 12.80, g + 16.25],
				1.05, 1.80, KAR_GLASS[1], 0.05)
	# Restore Wiejska frame for the silver-grey mansard roof (19.6-23.6 m) and 9 street dormers.
	_o = block_o
	_a = block_a
	_b = block_b
	var eave := g + KAR_EAVE_H
	var m_base := _urect(0.4, w - 0.4, -10.2, -0.3)
	var m_mid := _urect(1.8, w - 1.8, -8.8, -1.7)
	var m_top := _urect(3.0, w - 3.0, -7.2, -3.2)
	_frustum(m_base, eave, m_mid, eave + 2.8, KAR_ROOF)
	_frustum(m_mid, eave + 2.8, m_top, g + KAR_MANSARD_H, KAR_ROOF.lightened(0.06), KAR_ROOF.darkened(0.08))
	for du: float in _spread(2.2, w - 2.2, 9):
		kit_dormer(_w(du, -0.85), block_b, eave + 0.85, KAR_ROOF.lightened(0.05), KAR_FRAME, KAR_GLASS[0])
	# North and south side-wing hipped roofs, tucked strictly inside the trapezoid sides.
	_hip(cu0 * 0.5, (cv0 - 10.2) * 0.5, cu0 * 0.44, (10.2 + cv0) * -0.5, eave, 3.2, KAR_ROOF)
	_hip((cu1 + w) * 0.5, (cv0 - 10.2) * 0.5, (w - cu1) * 0.44, (10.2 + cv0) * -0.5, eave, 3.2, KAR_ROOF)
	# West back wing roof built in the west back edge's own frame so it never overhangs the angled wall (LoD2 25 m).
	var ba := ring[back_i]
	var bb := ring[(back_i + 1) % ring.size()]
	var bw := kit_front_out(ba, bb, _out(ring, ba, bb))
	var bw_base := _urect(0.8, bw - 0.8, -5.8, -0.3)
	var bw_top := _urect(2.2, bw - 2.2, -4.4, -1.7)
	_frustum(bw_base, eave, bw_top, g + KAR_BACK_H, KAR_ROOF.darkened(0.06), KAR_ROOF_DARK)


# --- 4. Kamienica Jakuba Lindelfelda (docs/landmarks/specs/wiejska_row.md) ------------------------

## Finds Kamienica Jakuba Lindelfelda's outline and registers the `lindelfelda` site (wiejska_row.md).
func _find_lindelfelda() -> void:
	_wjr_find("lindelfelda", LIN_NAME)


## Builds Kamienica Jakuba Lindelfelda: long cream Al. Ujazdowskie tenement with two courtyards, balconies and brick party wall (wiejska_row.md).
func _build_lindelfelda(site: Dictionary) -> void:
	var raw: PackedVector2Array = site.get("raw", PackedVector2Array())
	if raw.size() < 3:
		return
	var ring := _wjr_clean_ring(raw, 1.0)
	var north_i := _edge_facing(ring, Vector2(-0.29, -0.96).normalized(), 35.0)
	var south_i := _edge_facing(ring, Vector2(0.27, 0.96).normalized(), 30.0)
	var west_i := _edge_facing(ring, Vector2(-0.99, 0.16).normalized(), 25.0)
	if north_i < 0 or south_i < 0 or west_i < 0:
		push_error("lindelfelda: could not identify north/south/west edges from outline")
		return
	# Frame aligned to the north party wall: _o = NW corner on Al. Ujazdowskie, _a = east along north wall, _b = south.
	var na := ring[north_i]
	var nb := ring[(north_i + 1) % ring.size()]
	var n_out := _out(ring, na, nb)
	kit_front_out(na, nb, n_out)
	var block_o := _o if _o.x < (_o + _a * na.distance_to(nb)).x else (_o + _a * na.distance_to(nb))
	var block_a := (nb - na).normalized()
	if block_a.x < 0.0:
		block_a = -block_a
	var block_b := Vector2(-block_a.y, block_a.x)
	if block_b.y < 0.0:
		block_b = -block_b
	_o = block_o
	_a = block_a
	_b = block_b
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p in ring:
		var l := _local(p)
		lo = lo.min(l)
		hi = hi.max(l)
	var g := _ground_under(raw)
	_g = g
	_mode = M_STONE
	var none := Color(0, 0, 0, 0)
	# Stacked wall bands: darker plinth (0-4.5), cream main floors (4.5-12.0), lighter upper floors (12.0-19.5).
	_prism(ring, g - 0.5, g + LIN_GROUND_H, LIN_PLINTH, none, M_STONE)
	_prism(ring, g + LIN_GROUND_H, g + LIN_MID_H, LIN_WALL, none, M_STONE)
	_prism(ring, g + LIN_MID_H, g + LIN_EAVE_H, LIN_WALL.lightened(0.03), none, M_STONE)
	kit_ledge_ring(ring, g + LIN_GROUND_H - 0.16, 0.32, LIN_TRIM, 0.14)
	kit_ledge_ring(ring, g + 11.45, 0.20, LIN_TRIM, 0.10)
	var wa := ring[west_i]
	var wb := ring[(west_i + 1) % ring.size()]
	_lin_dress_avenue(wa, wb, _out(ring, wa, wb), g)
	# Dress the exposed south party wall (brick patch + west windows) and notched east courtyard walls.
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var ln := a.distance_to(b)
		var out := _out(ring, a, b)
		if i == south_i:
			_lin_dress_south_party(a, b, out, g)
		elif out.dot(block_a) > 0.75 and ln >= 3.0:
			var ew := kit_front_out(a, b, out)
			var nbays := maxi(1, roundi((ew - 1.0) / 3.4))
			kit_panes(_spread(0.8 if ew >= 3.2 else ew * 0.5, ew - 0.8 if ew >= 3.2 else ew * 0.5, nbays),
					[g + 1.35, g + 5.25, g + 8.85, g + 12.35, g + 15.85], 1.05, 1.85, LIN_GLASS[1], 0.06)
	_o = block_o
	_a = block_a
	_b = block_b
	_lin_courtyards_and_roof(ring, west_i, g, lo, hi)
	_collide(raw)
	_mode = M_STONE


## Dresses Lindelfelda's 11-bay Al. Ujazdowskie 22 street front: shops, arched gate, long 1st-floor balcony, hoods and pilasters (wiejska_row.md).
func _lin_dress_avenue(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	kit_flat(6.0)
	var cols := kit_rhythm(0.9, w - 0.9, [1.3, 1, 1, 1, 1, 1.35, 1, 1, 1, 1, 1.3])
	# Ground floor (darker plinth split cleanly at the gate): central arched gate + 10 glowing shop bays.
	kit_ledge(0.05, cols[5] - 1.45, g - 0.4, 0.85, LIN_PLINTH.darkened(0.18), 0.08)
	kit_ledge(cols[5] + 1.45, w - 0.05, g - 0.4, 0.85, LIN_PLINTH.darkened(0.18), 0.08)
	for k in cols.size():
		var cu := cols[k]
		if k == 5:
			kit_door(cu, g + 0.08, 3.85, 1.15, LIN_TRIM, PAL_IRON, true)
			_kquad(cu - 0.84, cu + 0.84, g + 0.45, g + 2.55, 0.11, LIN_SHOP_GLOW, M_PAVILION)
		else:
			var hw := 0.90 if (k == 0 or k == 10) else 0.76
			kit_shop_bay(cu, g + 0.55, g + 3.65, hw, LIN_TRIM, LIN_GLASS[0])
			_kquad(cu - hw + 0.08, cu + hw - 0.08, g + 0.65, g + 3.55, 0.08, LIN_SHOP_GLOW, M_PAVILION)
	kit_shade(0.08, cols[5] - 1.45, g + LIN_GROUND_H - 0.18, 0.35, LIN_PLINTH)
	kit_shade(cols[5] + 1.45, w - 0.08, g + LIN_GROUND_H - 0.18, 0.35, LIN_PLINTH)
	# Four upper storeys: 11 dressed casements per floor, stone window hoods on 2nd and 3rd floors.
	var sills := [g + 5.25, g + 8.85, g + 12.35, g + 15.85]
	var heights := [2.30, 2.20, 2.10, 1.90]
	var hws := [0.54, 0.52, 0.50, 0.48]
	for fl in sills.size():
		var sy: float = sills[fl]
		var wh: float = heights[fl]
		var hw: float = hws[fl]
		for k in cols.size():
			var cu := cols[k]
			var whw := hw + (0.10 if (k == 0 or k == 5 or k == 10) else 0.0)
			kit_casement(cu, sy, wh, whw, LIN_FRAME, _wjr_glass(LIN_GLASS, k, fl + 1), Bars.CROSS, true)
			if fl == 1 or fl == 2:
				kit_ledge(cu - whw - 0.22, cu + whw + 0.22, sy + wh + 0.19, 0.20, LIN_TRIM, 0.20)
				kit_shade(cu - whw - 0.16, cu + whw + 0.16, sy + wh + 0.18, 0.10, LIN_WALL)
	# Iconic iron balconies matching Street View: full-width 1st-floor run, paired 2nd-floor runs, stacked ends & center.
	var gap := minf(0.90, (cols[1] - cols[0]) * 0.38)
	kit_balcony_run(cols[1] - gap, cols[9] + gap, float(sills[0]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 1.05, LIN_WALL)
	for bk: int in [0, 10]:
		kit_balcony_run(cols[bk] - gap, cols[bk] + gap, float(sills[0]) - 0.18, Rail.SOLID, LIN_TRIM, LIN_PLINTH, 1.05, LIN_WALL)
		kit_balcony_run(cols[bk] - gap, cols[bk] + gap, float(sills[1]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.95, LIN_WALL)
		kit_balcony_run(cols[bk] - gap, cols[bk] + gap, float(sills[2]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.90, LIN_WALL)
		kit_balcony_run(cols[bk] - gap, cols[bk] + gap, float(sills[3]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.85, LIN_WALL)
	kit_balcony_run(cols[2] - 0.90, cols[3] + 0.90, float(sills[1]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.95, LIN_WALL)
	kit_balcony_run(cols[7] - 0.90, cols[8] + 0.90, float(sills[1]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.95, LIN_WALL)
	kit_balcony_run(cols[5] - 1.10, cols[5] + 1.10, float(sills[2]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.95, LIN_WALL)
	kit_balcony_run(cols[5] - 1.05, cols[5] + 1.05, float(sills[3]) - 0.18, Rail.SCREEN, PAL_IRON, LIN_PLINTH, 0.90, LIN_WALL)
	# Giant pilasters framing the end bays and center portal bay, plus heavy main cornice and shadow.
	for pu: float in [cols[0] + 1.35, cols[5] - 1.35, cols[5] + 1.35, cols[10] - 1.35]:
		kit_pilaster(pu, g + LIN_GROUND_H + 0.20, g + LIN_EAVE_H - 0.95, LIN_TRIM, 0.44, 0.14)
	kit_shade(0.05, w - 0.05, g + LIN_EAVE_H - 0.92, 0.55, LIN_WALL.lightened(0.03))
	kit_cornice(0.55, w - 0.55, g + LIN_EAVE_H - 0.50, LIN_TRIM, 0.50, 0.65)


## Dresses Lindelfelda's exposed south party wall: weathered brick firewall panel and 3 west window stacks (face000, wiejska_row.md).
func _lin_dress_south_party(a: Vector2, b: Vector2, out: Vector2, g: float) -> void:
	var w := kit_front_out(a, b, out)
	# Orient west end (smaller world x) cleanly regardless of edge direction.
	var p0 := _w(0.0, 0.0)
	var p1 := _w(w, 0.0)
	var west_is_0 := p0.x < p1.x
	var br_u0 := w * 0.55 if west_is_0 else w * 0.12
	var br_u1 := w * 0.88 if west_is_0 else w * 0.45
	_kquad(br_u0, br_u1, g + LIN_GROUND_H + 0.25, g + LIN_EAVE_H - 0.20, 0.04, LIN_BRICK)
	var win_u0 := 2.2 if west_is_0 else w - 9.8
	var win_u1 := 9.8 if west_is_0 else w - 2.2
	var cols := kit_rhythm(win_u0, win_u1, [1, 1, 1])
	for fl in 4:
		var sy := g + 5.25 + float(fl) * 3.50
		for k in cols.size():
			kit_casement(cols[k], sy, 1.95, 0.46, LIN_FRAME, _wjr_glass(LIN_GLASS, k, fl + 1), Bars.CROSS, true)


## Cuts Lindelfelda's two open inner courtyards with dressed walls and builds dark-grey pitched roofs with dormers and skylights (wiejska_row.md).
func _lin_courtyards_and_roof(ring: PackedVector2Array, west_i: int, g: float, lo: Vector2, hi: Vector2) -> void:
	var block_o := _o
	var block_a := _a
	var block_b := _b
	# Two open inner courtyards positioned inside the 54 x 28 m outline (matching 3D Tiles top view).
	var c1 := _urect(lo.x + 12.5, lo.x + 24.5, lo.y + 6.2, hi.y - 6.8)
	var c2 := _urect(lo.x + 30.8, lo.x + 39.2, lo.y + 6.8, hi.y - 7.4)
	_mode = M_STONE
	_cap_holes(ring, [c1, c2], g + LIN_EAVE_H, LIN_ROOF.darkened(0.10))
	for court: PackedVector2Array in [c1, c2]:
		_cap(court, g + 0.05, PAL_GREY_GRANITE)
		for i in court.size():
			var ca := court[i]
			var cb := court[(i + 1) % court.size()]
			var inward := -_out(court, ca, cb)
			var cw := kit_front_out(ca, cb, inward)
			_wall(_w(0.0, 0.0), _w(cw, 0.0), g - 0.4, g + LIN_EAVE_H, _b, LIN_WALL.darkened(0.08))
			var nb := maxi(2, roundi((cw - 1.4) / 3.4))
			kit_panes(_spread(0.9, cw - 0.9, nb), [g + 1.4, g + 5.25, g + 8.85, g + 12.35, g + 15.85],
					1.05, 1.85, LIN_GLASS[2], 0.05)
	var eave := g + LIN_EAVE_H
	# West Al. Ujazdowskie main wing roof and 5 dormers built in the west wall's own frame so it aligns cleanly.
	var wa := ring[west_i]
	var wb := ring[(west_i + 1) % ring.size()]
	var w_out := _out(ring, wa, wb)
	var ww := kit_front_out(wa, wb, w_out)
	_hip(ww * 0.5, -5.2, ww * 0.48, 4.9, eave, LIN_ROOF_MAIN - LIN_EAVE_H, LIN_ROOF)
	for du: float in _spread(3.0, ww - 3.0, 5):
		kit_dormer(_w(du, -1.15), w_out, eave + 0.90, LIN_ROOF.lightened(0.08), LIN_FRAME, LIN_GLASS[0])
	# North, south, middle transverse, and east wing pitched roofs (19.5-22.5 m) framing both courtyards.
	_o = block_o
	_a = block_a
	_b = block_b
	var wing_rise := LIN_ROOF_WING - LIN_EAVE_H
	_hip((lo.x + 12.3 + lo.x + 45.5) * 0.5, lo.y + 3.2, (45.5 - 12.3) * 0.5, 2.8, eave, wing_rise, LIN_ROOF)
	_hip((lo.x + 12.3 + lo.x + 45.5) * 0.5, hi.y - 3.6, (45.5 - 12.3) * 0.5, 3.0, eave, wing_rise, LIN_ROOF)
	_hip(lo.x + 27.6, (lo.y + 6.0 + hi.y - 6.6) * 0.5, 2.9, (hi.y - lo.y - 12.6) * 0.5, eave, wing_rise - 0.15, LIN_ROOF)
	_hip(lo.x + 42.4, (lo.y + 6.4 + hi.y - 7.0) * 0.5, 3.0, (hi.y - lo.y - 13.4) * 0.5, eave, wing_rise - 0.15, LIN_ROOF)
	# Three skylight strips along the inner wing ridges (matching 3D Tiles top view).
	for sk: Array in [[lo.x + 18.5, lo.y + 3.2, 2.2, 0.85], [lo.x + 18.5, hi.y - 3.6, 2.2, 0.85], [lo.x + 27.6, (lo.y + hi.y) * 0.5, 0.9, 2.4]]:
		_lbox(float(sk[0]), float(sk[1]), float(sk[2]), float(sk[3]), eave + wing_rise - 0.25, eave + wing_rise + 0.35,
				LIN_ROOF.lightened(0.18), M_STONE, PAL_GLASS_PALE)


# --- Pomnik Polskiego Państwa Podziemnego i Armii Krajowej, Wiejska -----------------------------
# The north-up 3D view sets the plan, and the obliques show the thin, bowed section.
# See docs/landmarks/specs/pomnik_ak.md.
const AK_ORIGIN := Vector2(156.8, 971.9)
const AK_AXIS := Vector2(0.997, 0.075)
const AK_STONE := Color("#eeeee8")
const AK_PAVING := Color("#cec8bd")
const AK_BRONZE := Color("#31302c")
const AK_DECK := 0.24
const AK_BLADE_BAYS := 4
# Horizontal sections: height, left and right u, left and right v, bow depth, thickness.
const AK_BLADE := [
	[5.8, -3.10, 1.95, 0.65, 0.08, 1.05, 0.68],
	[8.5, -3.12, 1.48, 0.59, -0.03, 1.03, 0.66],
	[12.0, -3.20, 1.43, 0.49, -0.15, 1.04, 0.62],
	[17.0, -3.31, 1.91, 0.31, -0.24, 1.08, 0.60],
	[22.0, -3.44, 2.52, 0.14, -0.33, 1.21, 0.56],
	[23.5, -3.49, 2.88, 0.02, -0.37, 1.23, 0.43],
	[24.3, -3.53, 3.97, -0.16, -0.59, 1.28, 0.25],
]
const AK_CROWN := [0.0, 1.0, 2.25, 4.33, 7.7]
# Beyond the last full-height bay, the same granite face turns into the low wall.
# Each entry is u, front v, height above grade, and thickness.
const AK_SWEEP := [
	Vector4(2.36, 0.50, 4.55, 0.78), Vector4(2.88, 0.97, 3.33, 0.85),
	Vector4(3.64, 1.54, 2.45, 0.90), Vector4(4.65, 2.26, 1.84, 0.95),
	Vector4(5.96, 3.19, 1.48, 0.98), Vector4(7.58, 4.38, 1.36, 0.98),
	Vector4(10.0, 6.08, 1.34, 0.98), Vector4(13.0, 8.19, 1.34, 0.98),
	Vector4(16.7, 10.62, 1.34, 0.98),
]
# The mapped paving is triangular. The stair treads end at its straight Matejki edge.
const AK_PLAZA := [
	[140.7, 990.6], [179.3, 985.7], [165.9, 968.7], [163.8, 967.7],
	[161.0, 966.7], [156.1, 967.0], [153.8, 967.9], [151.7, 969.2],
	[150.1, 970.8], [148.9, 972.5],
]
# Rear rim stations in game x/z, followed by their height above the platform.
const AK_RIM := [
	Vector3(140.95, 990.38, 0.18), Vector3(144.45, 982.85, 0.34),
	Vector3(149.45, 972.80, 0.56), Vector3(151.13, 970.52, 0.64),
	Vector3(153.62, 968.58, 0.68), Vector3(156.55, 967.49, 0.69),
	Vector3(160.83, 967.19, 0.69), Vector3(163.58, 968.18, 0.65),
	Vector3(165.56, 969.25, 0.52),
]


func _find_pomnik_ak() -> void:
	_add_site("pomnik_ak", [_pts([139.7, 992.4, 180.6, 987.5, 170.4, 971.9,
			164.4, 965.9, 155.3, 965.9, 148.0, 971.1])])


func _build_pomnik_ak() -> void:
	_o = AK_ORIGIN
	_a = AK_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	_ak_platform()
	_ak_rim()
	var foot := _ak_blade()
	_ak_stone_joints(foot)
	_ak_kotwica(foot)
	_ak_dedication(foot)
	_ak_panels()
	_ak_wreaths()


## Local u follows the width of the blade. Positive v points into the forecourt.
func _ak_point(u: float, v: float, y: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, _g + y, p.y)


## Use the surface's own normal even on sloping faces, oriented toward the expected outside.
func _ak_face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, toward: Vector3, colour: Color) -> void:
	var normal := ((b - a).cross(c - a) + (c - a).cross(d - a)).normalized()
	_quad(a, b, c, d, normal if normal.dot(toward) > 0.0 else -normal, colour)


func _ak_blade_section(index: int) -> PackedVector4Array:
	var section: Array = AK_BLADE[index]
	var stations := PackedVector4Array()
	for i in AK_BLADE_BAYS + 1:
		var t := float(i) / AK_BLADE_BAYS
		var u := lerpf(section[1], section[2], t)
		var v := lerpf(section[3], section[4], t) - float(section[5]) * 4.0 * t * (1.0 - t)
		var y := float(section[0])
		if index == AK_BLADE.size() - 1:
			y += AK_CROWN[i]
		stations.append(Vector4(u, v, y, section[6]))
	return stations


func _ak_blade() -> PackedVector4Array:
	var join := _ak_blade_section(0)
	var foot := join.duplicate()
	foot.append_array(PackedVector4Array(AK_SWEEP))
	var base := foot.duplicate()
	for i in base.size():
		var p := base[i]
		base[i] = Vector4(p.x, p.y, AK_DECK - 0.035, p.w)
	_ak_blade_band(base, foot)
	for i in range(AK_BLADE_BAYS, foot.size() - 1):
		_ak_blade_cap(foot[i], foot[i + 1])

	var previous := join
	for i in range(1, AK_BLADE.size()):
		var next := _ak_blade_section(i)
		_ak_blade_band(previous, next)
		previous = next
	for i in AK_BLADE_BAYS:
		_ak_blade_cap(previous[i], previous[i + 1])

	# Narrow boxes follow the footprint of the bowed blade and its wall at car height.
	for i in foot.size() - 1:
		var a := foot[i]
		var b := foot[i + 1]
		var start := _w(a.x, a.y - a.w * 0.5)
		var end := _w(b.x, b.y - b.w * 0.5)
		var half_width := minf(a.w, b.w) * 0.5 * absf(start.direction_to(end).dot(_a))
		_ak_wall_box(start, end, half_width, minf(a.z, b.z))
	return foot


func _ak_blade_band(bottom: PackedVector4Array, top: PackedVector4Array) -> void:
	var front := Vector3(_b.x, 0, _b.y)
	for i in bottom.size() - 1:
		var a := bottom[i]
		var b := bottom[i + 1]
		var c := top[i + 1]
		var d := top[i]
		_ak_face(_ak_point(a.x, a.y, a.z), _ak_point(b.x, b.y, b.z),
				_ak_point(c.x, c.y, c.z), _ak_point(d.x, d.y, d.z), front, AK_STONE)
		_ak_face(_ak_point(a.x, a.y - a.w, a.z), _ak_point(b.x, b.y - b.w, b.z),
				_ak_point(c.x, c.y - c.w, c.z), _ak_point(d.x, d.y - d.w, d.z),
				-front, AK_STONE.darkened(0.035))
	var along := Vector3(_a.x, 0, _a.y)
	for i in [0, bottom.size() - 1]:
		var a := bottom[i]
		var b := top[i]
		_ak_face(_ak_point(a.x, a.y, a.z), _ak_point(a.x, a.y - a.w, a.z),
				_ak_point(b.x, b.y - b.w, b.z), _ak_point(b.x, b.y, b.z),
				-along if i == 0 else along, AK_STONE.lightened(0.05))


func _ak_blade_cap(a: Vector4, b: Vector4) -> void:
	_ak_face(_ak_point(a.x, a.y, a.z), _ak_point(b.x, b.y, b.z),
			_ak_point(b.x, b.y - b.w, b.z), _ak_point(a.x, a.y - a.w, a.z),
			Vector3.UP, AK_STONE.lightened(0.08))


## Put relief and lettering on the same ruled surface as the front of the foot.
func _ak_front(foot: PackedVector4Array, u: float, y: float, relief: float) -> Vector3:
	for i in range(1, foot.size()):
		var b := foot[i]
		if u <= b.x:
			var a := foot[i - 1]
			return _ak_point(u, lerpf(a.y, b.y, inverse_lerp(a.x, b.x, u)) + relief, y)
	return _ak_point(u, foot[-1].y + relief, y)


## The fine granite joints are most visible from the street, below the blade's first section.
func _ak_stone_joints(foot: PackedVector4Array) -> void:
	var normal := Vector3(_b.x, 0, _b.y)
	var colour := AK_STONE.darkened(0.09)
	for y: float in [1.18, 2.17, 4.13, 5.11]:
		for i in AK_BLADE_BAYS:
			var a := foot[i]
			var b := foot[i + 1]
			_quad(_ak_point(a.x, a.y + 0.029, y), _ak_point(b.x, b.y + 0.029, y),
					_ak_point(b.x, b.y + 0.029, y + 0.018),
					_ak_point(a.x, a.y + 0.029, y + 0.018), normal, colour)


func _ak_dedication(foot: PackedVector4Array) -> void:
	const TEXT := "TOBIE OJCZYZNO — ARMIA KRAJOWA"
	var pitch := 12.05 / PixelFont.width(TEXT)
	var normal := Vector3(_b.x, 0, _b.y)
	var cursor := 4.38
	for letter in TEXT:
		var rows: Array = PixelFont.GLYPHS.get(letter, [])
		for row in rows.size():
			var line: String = rows[row] + "."
			var start := -1
			for column in line.length():
				if line[column] == "#":
					if start < 0:
						start = column
				elif start >= 0:
					var u0 := cursor + start * pitch
					var u1 := cursor + column * pitch
					var y1 := 1.14 - row * 0.052
					var y0 := y1 - 0.052
					_quad(_ak_front(foot, u0, y0, 0.035), _ak_front(foot, u1, y0, 0.035),
							_ak_front(foot, u1, y1, 0.035), _ak_front(foot, u0, y1, 0.035),
							normal, AK_BRONZE.lightened(0.16))
					start = -1
		cursor += (PixelFont.char_width(letter) + PixelFont.GAP) * pitch


func _ak_kotwica(foot: PackedVector4Array) -> void:
	var anchor := PackedVector2Array([
		Vector2(-0.09, 0.93), Vector2(0.075, 0.93), Vector2(0.075, -0.48),
		Vector2(0.31, -0.57), Vector2(0.49, -0.51), Vector2(0.59, -0.39),
		Vector2(0.54, -0.31), Vector2(0.75, -0.19), Vector2(0.77, -0.45),
		Vector2(0.70, -0.43), Vector2(0.63, -0.63), Vector2(0.48, -0.73),
		Vector2(0.28, -0.74), Vector2(0.0, -0.64), Vector2(-0.31, -0.74),
		Vector2(-0.51, -0.71), Vector2(-0.65, -0.58), Vector2(-0.71, -0.43),
		Vector2(-0.79, -0.45), Vector2(-0.76, -0.19), Vector2(-0.56, -0.31),
		Vector2(-0.62, -0.40), Vector2(-0.51, -0.54), Vector2(-0.33, -0.59),
		Vector2(-0.09, -0.48),
	])
	var outside := PackedVector2Array([
		Vector2(0.075, 0.93), Vector2(0.35, 0.91), Vector2(0.51, 0.78),
		Vector2(0.56, 0.59), Vector2(0.49, 0.41), Vector2(0.30, 0.32),
		Vector2(0.075, 0.32),
	])
	var inside := PackedVector2Array([
		Vector2(0.075, 0.77), Vector2(0.28, 0.75), Vector2(0.36, 0.68),
		Vector2(0.39, 0.59), Vector2(0.35, 0.51), Vector2(0.26, 0.47),
		Vector2(0.075, 0.47),
	])
	var normal := Vector3(_b.x, 0, _b.y)
	var relief := func(p: Vector2, depth: float) -> Vector3:
		return _ak_front(foot, p.x - 0.22, p.y + 3.08, depth)
	var tri := Geometry2D.triangulate_polygon(anchor)
	var uv := Vector2(-1, -1)
	for i in range(0, tri.size(), 3):
		_tri(relief.call(anchor[tri[i]], 0.085), relief.call(anchor[tri[i + 1]], 0.085),
				relief.call(anchor[tri[i + 2]], 0.085), normal, AK_BRONZE, uv, uv, uv, -1.0)

	for i in outside.size() - 1:
		_quad(relief.call(outside[i], 0.085), relief.call(outside[i + 1], 0.085),
				relief.call(inside[i + 1], 0.085), relief.call(inside[i], 0.085), normal, AK_BRONZE)

	# Outline the relief, leaving the two joins of the P open on the stem.
	var rim := PackedVector2Array([anchor[2]])
	rim.append_array(anchor.slice(3))
	rim.append(anchor[0])
	rim.append_array(outside)
	for i in rim.size() - 1:
		var a := rim[i]
		var b := rim[i + 1]
		var side := (b - a).orthogonal()
		_ak_face(relief.call(a, -0.015), relief.call(b, -0.015),
				relief.call(b, 0.085), relief.call(a, 0.085),
				Vector3(_a.x * side.x, side.y, _a.y * side.x), AK_BRONZE.darkened(0.13))
	for i in inside.size() - 1:
		var a := inside[i]
		var b := inside[i + 1]
		var side := (a - b).orthogonal()
		_ak_face(relief.call(a, -0.015), relief.call(b, -0.015),
				relief.call(b, 0.085), relief.call(a, 0.085),
				Vector3(_a.x * side.x, side.y, _a.y * side.x), AK_BRONZE.darkened(0.13))


func _ak_platform() -> void:
	var plaza := PackedVector2Array()
	for p: Array in AK_PLAZA:
		plaza.append(Vector2(p[0], p[1]))
	_prism(plaza, _g - 0.8, _g + AK_DECK, AK_PAVING.darkened(0.10), AK_PAVING)
	var inner_left := plaza[0]
	var inner_right := plaza[1]
	var steps := [
		[Vector2(140.2, 991.5), Vector2(179.95, 986.6), 0.06],
		[Vector2(139.75, 992.3), Vector2(180.52, 987.5), -0.12],
	]
	for row: Array in steps:
		var left: Vector2 = row[0]
		var right: Vector2 = row[1]
		var top := _g + float(row[2])
		var tread := PackedVector2Array([inner_left, inner_right, right, left])
		_cap(tread, top, AK_PAVING.lightened(0.08))
		for i in range(1, 4):
			var a := tread[i]
			var b := tread[(i + 1) % 4]
			_wall(a, b, _g - 0.8, top, _out(tread, a, b), AK_PAVING.darkened(0.14))
		inner_left = left
		inner_right = right

	# Thin slab joints stay in the open portion of the fan.
	for line: Array in [
		[Vector2(141.1, 989.6), Vector2(178.1, 985.0)],
		[Vector2(143.8, 984.1), Vector2(174.0, 980.5)],
		[Vector2(146.3, 978.8), Vector2(169.3, 975.9)],
		[Vector2(149.1, 973.3), Vector2(165.0, 971.4)],
		[Vector2(150.4, 988.4), Vector2(152.0, 973.0)],
		[Vector2(161.7, 987.0), Vector2(158.3, 972.4)],
		[Vector2(172.5, 985.7), Vector2(164.2, 971.6)],
	]:
		var a: Vector2 = line[0]
		var b: Vector2 = line[1]
		var across := (b - a).normalized().orthogonal() * 0.034
		var y := _g + AK_DECK + 0.024
		_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y),
				Vector3(b.x + across.x, y, b.y + across.y), Vector3(a.x + across.x, y, a.y + across.y),
				Vector3.UP, AK_PAVING.darkened(0.09))


func _ak_rim() -> void:
	var inner := PackedVector3Array()
	var outer := PackedVector3Array()
	for i in AK_RIM.size():
		var p: Vector3 = AK_RIM[i]
		var before: Vector3 = AK_RIM[maxi(i - 1, 0)]
		var after: Vector3 = AK_RIM[mini(i + 1, AK_RIM.size() - 1)]
		var inset := Vector2(before.y - after.y, after.x - before.x).normalized() * 0.24
		var y := _g + AK_DECK + p.z
		inner.append(Vector3(p.x + inset.x, y, p.y + inset.y))
		outer.append(Vector3(p.x - inset.x, y, p.y - inset.y))
	var base_y := _g - 0.65
	for i in inner.size() - 1:
		var a := inner[i]
		var b := inner[i + 1]
		var c := outer[i + 1]
		var d := outer[i]
		_ak_face(a, b, c, d, Vector3.UP, AK_STONE.darkened(0.08))
		for edge: Array in [[a, b, a - d], [d, c, d - a]]:
			var p: Vector3 = edge[0]
			var q: Vector3 = edge[1]
			_ak_face(p, q, Vector3(q.x, base_y, q.z), Vector3(p.x, base_y, p.z),
					edge[2], AK_PAVING.darkened(0.02))
		if minf(AK_RIM[i].z, AK_RIM[i + 1].z) >= 0.5:
			_ak_wall_box(Vector2((a.x + d.x) * 0.5, (a.z + d.z) * 0.5),
					Vector2((b.x + c.x) * 0.5, (b.z + c.z) * 0.5),
					0.23, minf(a.y, b.y) - _g)
	for i in [0, inner.size() - 1]:
		var a := inner[i]
		var b := outer[i]
		var next := inner[1] if i == 0 else inner[-2]
		_ak_face(a, b, Vector3(b.x, base_y, b.z), Vector3(a.x, base_y, a.z),
				a - next, AK_PAVING)


func _ak_wall_box(a: Vector2, b: Vector2, half_width: float, height: float) -> void:
	var edge := (b - a).normalized().orthogonal() * half_width
	var ring := PackedVector2Array([a - edge, b - edge, b + edge, a + edge])
	_collide_span(ring, _g + AK_DECK - 0.04, _g + height)


func _ak_panels() -> void:
	for i in 3:
		var u := 16.82 + i * 0.97
		var v := 11.05 + i * 0.50
		var height: float = [2.18, 2.83, 2.41][i]
		var ring := _rect(u, v, 0.45, 0.49)
		_prism(ring, _g + AK_DECK - 0.03, _g + AK_DECK + height,
				AK_STONE.darkened(0.11), AK_STONE.darkened(0.05))
		_collide_span(ring, _g + AK_DECK, _g + AK_DECK + height)
		var normal := Vector3(_b.x, 0, _b.y)
		var face := v + 0.522
		for j in 5:
			var y := AK_DECK + height - 0.92 - j * 0.18
			var width := 0.25 if j < 4 else 0.16
			_quad(_ak_point(u - width, face, y), _ak_point(u + width, face, y),
					_ak_point(u + width, face, y + 0.044), _ak_point(u - width, face, y + 0.044),
					normal, AK_PAVING.darkened(0.29))
		if i == 1:
			_ak_panel_cross(u, face, AK_DECK + height - 0.44)
	_lbox(10.3, 7.7, 0.58, 0.39, _g + AK_DECK - 0.02, _g + AK_DECK + 0.12,
			AK_PAVING.darkened(0.16), M_STONE, AK_STONE.darkened(0.24))


func _ak_panel_cross(u: float, v: float, y: float) -> void:
	var normal := Vector3(_b.x, 0, _b.y)
	var inner := PackedVector2Array([
		Vector2(-0.037, 0.037), Vector2(0.037, 0.037),
		Vector2(0.037, -0.037), Vector2(-0.037, -0.037),
	])
	_quad(_ak_point(u - 0.037, v, y - 0.037), _ak_point(u + 0.037, v, y - 0.037),
			_ak_point(u + 0.037, v, y + 0.037), _ak_point(u - 0.037, v, y + 0.037), normal, AK_BRONZE)
	for i in inner.size():
		var turn := -i * PI * 0.5
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		var c := Vector2(0.095, 0.21).rotated(turn)
		var d := Vector2(-0.095, 0.21).rotated(turn)
		_quad(_ak_point(u + a.x, v, y + a.y), _ak_point(u + b.x, v, y + b.y),
				_ak_point(u + c.x, v, y + c.y), _ak_point(u + d.x, v, y + d.y), normal, AK_BRONZE)


func _ak_wreaths() -> void:
	var leaf := Color("#48563f")
	var palette := [Color("#a6323c"), Color("#eee7d8"), Color("#b84042")]
	for i in 4:
		var p := _w(-2.15 + i * 1.07, 1.35 + (i % 2) * 0.46)
		var y := _g + AK_DECK
		var bunch := _circle(p, 0.62, 7)
		_pyramid(bunch, y - 0.02, y + 0.44, leaf)
		for j in 4:
			var c := p + Vector2.from_angle(j * TAU / 4.0 + i * 0.5) * 0.26
			_pyramid(_circle(c, 0.20, 6), y + 0.17, y + 0.41 + (j % 2) * 0.11,
					palette[(i + j) % palette.size()])


# --- Dom Oficerski FKW (docs/landmarks/specs/dom_oficerski.md) ----------------------------------
const DOM_OFICERSKI_WALL := Color("#f1f3f0")  # Mapped plaster and tile, checked on the park views.
const DOM_OFICERSKI_TILE := Color("#af6156")
const DOM_OFICERSKI_BASE := Color("#a39c8e")
const DOM_OFICERSKI_FRAME := Color("#c4bab0")
const DOM_OFICERSKI_GLASS := Color("#64717b")


## Roofs of the Myśliwiecka house, including the staggered hips around the west court.
func _build_dom_oficerski(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var wall := DOM_OFICERSKI_WALL
	var tile := DOM_OFICERSKI_TILE
	var eave := _g + 17.8
	_prism(kit_ccw(outline), _g - 1.0, eave, wall, tile)

	kit_front(outline[28], outline[0])
	_hip(16.48, 22.55, 6.20, 13.45, eave, 5.9, tile)
	_hip(5.58, 5.53, 5.67, 5.65, eave, 5.3, tile.lightened(0.05))
	_hip(17.84, 9.39, 6.85, 5.73, eave, 4.9, tile)
	_hip(5.68, 39.63, 5.64, 5.56, eave, 5.4, tile.lightened(0.03))
	_hip(17.99, 35.52, 6.86, 5.74, eave, 4.9, tile.darkened(0.04))

	var stair := outline.slice(15, 26)
	var stair_ridge := _w(9.8, 22.55)
	var tip := PackedVector2Array()
	for point in stair:
		tip.append(stair_ridge.lerp(point, 0.07))
	_frustum(stair, eave, tip, eave + 3.0, tile, tile)
	_dom_oficerski_shed(eave)
	kit_front(outline[28], outline[0])
	# Long plastered chimney banks on the roof spine and the west pavilion hips.
	var stack := wall.darkened(0.23)
	_lbox(16.6, 21.5, 0.36, 2.65, eave + 4.25, eave + 6.48, stack)
	_lbox(16.55, 31.1, 0.43, 1.82, eave + 3.1, eave + 5.9, stack)
	_lbox(5.35, 5.75, 1.75, 0.33, eave + 3.05, eave + 5.7, stack)
	_lbox(5.85, 39.5, 1.52, 0.36, eave + 3.05, eave + 5.8, stack)
	# The west pavilions have shorter gabled dormer silhouettes.
	var origin := _w(0.0, 0.0)
	kit_front(origin, _w(0.0, 1.0))
	_gable(1.8, 5.35, -5.45, 1.85, eave + 1.7, 1.85, tile.darkened(0.25), tile)
	_gable(43.25, 39.7, -5.55, 2.05, eave + 1.7, 2.15, tile.darkened(0.25), tile)
	_dom_oficerski_elevations(outline, eave)
	_collide(outline)


## The broad east dormer has a single shed plane that runs back into the main pitch.
func _dom_oficerski_shed(eave: float) -> void:
	var plan := _lpoly([[22.15, 18.0], [22.15, 26.45], [18.1, 26.45], [18.1, 18.0]])
	var top := PackedVector3Array()
	var face := DOM_OFICERSKI_WALL.darkened(0.43)
	for i in plan.size():
		var p := plan[i]
		top.append(Vector3(p.x, eave + (3.2 if i < 2 else 5.6), p.y))
	for i in plan.size():
		var j := (i + 1) % plan.size()
		var out := _out(plan, plan[i], plan[j])
		_quad(Vector3(plan[i].x, eave, plan[i].y), Vector3(plan[j].x, eave, plan[j].y),
				top[j], top[i], Vector3(out.x, 0.0, out.y), face)
	var normal := (Vector3(_a.x, 0.0, _a.y) * (2.4 / 4.05) + Vector3.UP).normalized()
	_quad(top[0], top[1], top[2], top[3], normal, DOM_OFICERSKI_TILE)
	var width := kit_front(plan[1], plan[0])
	kit_night("flats_warm", 23.7)
	kit_flat(6.0)
	var dormer := kit_rhythm(0.65, width - 0.65, [1, 1, 1.1, 1])
	kit_casements(dormer, [eave + 2.08], 0.86, 0.51,
			DOM_OFICERSKI_FRAME, DOM_OFICERSKI_GLASS, Bars.MULLION, false)
	kit_shade(0.05, width - 0.05, eave + 3.15, 0.16, face)


## The end fronts are unequal. Each pavilion, the park spine and the court returns have their
## own grouping as seen from outside.
func _dom_oficerski_elevations(outline: PackedVector2Array, eave: float) -> void:
	var wall := DOM_OFICERSKI_WALL
	var frame := DOM_OFICERSKI_FRAME
	var glass := DOM_OFICERSKI_GLASS
	var fronts := {
		28: [-0.72, 1, 1, -0.72],
		2: [1.15, 0.8, 0.8, 1],
		3: [1.12, 0.83, 1.12],
		5: [1, 1.2, 1, -0.48],
		7: [1, 0.9, 1.1],
		8: [1.05, 0.83, 1.12],
		11: [-0.66, 1, 1, -0.66],
		12: [1.05, 1, -0.4],
		27: [1, -0.36, 1],
	}
	for i: int in fronts:
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		var cols := kit_rhythm(0.62, width - 0.62, fronts[i])
		var sill_rows: Array[float] = [_g + 4.81, _g + 8.11, _g + 11.39]
		kit_night("flats_warm", eave - _g)
		kit_flat(6.0)
		var bars := Bars.MULLION if i in [11, 12, 27] else Bars.CROSS
		if i in [3, 7]:
			kit_casements([cols[0], cols[2]], sill_rows, 1.67, 0.64, frame, glass, bars)
			kit_casements([cols[1]], [_g + 5.04, _g + 8.35, _g + 11.62], 1.22, 0.38, frame, glass, bars)
		else:
			kit_casements(cols, sill_rows, 1.67, 0.64, frame, glass, bars)
		kit_casements(cols, [_g + 15.13], 1.08, 0.49, frame, glass, Bars.MULLION, false)
		var base := DOM_OFICERSKI_BASE.lerp(wall, 0.65)
		_kquad(0.02, width - 0.02, _g - 0.93, _g + 3.95, 0.024, base)
		_kquad(0.05, width - 0.05, _g + 3.76, _g + 3.95, 0.053, DOM_OFICERSKI_BASE)
		kit_ledge(0.05, width - 0.05, _g + 14.23, 0.22, wall.darkened(0.13), 0.2)
		kit_shade(0.06, width - 0.06, _g + 14.2, 0.18, wall)
		kit_shade(0.06, width - 0.06, eave - 0.12, 0.2, wall)
		var lower_cols := cols.slice(0, 2) if i == 2 else cols
		if i in [28, 11]:
			for u: float in lower_cols:
				kit_round_window(_w(u, 0.028), _a, _b, _g + 0.89, _g + 2.25, 0.51, DOM_OFICERSKI_BASE, glass)
		else:
			kit_face(0.029)
			kit_casements(lower_cols, [_g + 1.06], 1.51, 0.53, frame, glass, Bars.MULLION, false)
			kit_face(0.0)
		if i == 8:
			var balcony := cols[1]
			kit_balcony_run(balcony - 1.03, balcony + 1.03, _g + 8.05,
					Rail.SCREEN, frame.darkened(0.46), wall.darkened(0.14), 0.51, wall)

	for i: int in [13, 14, 25, 26]:
		var a := outline[i]
		var b := outline[i + 1]
		var width := kit_front_out(a, b, _out(outline, a, b))
		var cols := _spread(0.76, width - 0.76, 2)
		kit_night("flats_warm", eave - _g)
		kit_flat(6.0)
		kit_panes(cols, [_g + 1.18, _g + 4.85, _g + 8.15, _g + 11.43], 1.12, 1.55, glass)
		kit_panes(cols, [_g + 15.16], 0.92, 0.97, glass)
		kit_shade(0.06, width - 0.06, _g + 14.24, 0.2, wall)

	var stair_a := outline[20]
	var stair_b := outline[21]
	var mid := kit_front_out(stair_a, stair_b, _out(outline, stair_a, stair_b)) * 0.5
	kit_night("glass_lantern", eave - _g)
	for y: float in [3.95, 7.25, 10.55, 14.02]:
		kit_stair_strip(mid, _g + y, _g + y + 1.42, 0.23, frame, Color("#a09179"), 1.42)
	_kquad(mid - 0.30, mid + 0.30, _g + 0.45, _g + 2.9, 0.032, DOM_OFICERSKI_BASE.darkened(0.28))
	kit_lobby(mid - 0.21, mid + 0.21, 2.75, Color("#a58c66"))


# --- Kamienica Leona Breslauera (docs/landmarks/specs/breslauer.md) ------------------------------
const BRESLAUER_WALL := Color("#b9b4a8")  # Weathered plaster and brick in the 3D and street views.
const BRESLAUER_COURT_WALL := Color("#92786d")
const BRESLAUER_ROOF := Color("#555661")
const BRESLAUER_ACCENT := Color("#8f8070")
const BRESLAUER_FRAME := Color("#524d47")
const BRESLAUER_GLASS := Color("#59636b")


## Górnośląska 22 has four roof ranges around an open, brick-walled court.
func _build_breslauer(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var width := kit_front(outline[6], outline[5])
	var court := _lpoly([[7.4, -13.0], [21.0, -13.0], [21.0, -23.2], [7.4, -23.2]])
	var eave := _g + 17.1
	_prism(kit_ccw(outline), _g - 1.0, eave, BRESLAUER_WALL, Color.TRANSPARENT)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		_wall(a, b, _g - 1.0, eave, -_out(court, a, b), BRESLAUER_COURT_WALL)
	_cap_holes(kit_ccw(outline), [kit_ccw(court)], eave, BRESLAUER_ROOF)
	_breslauer_roof(PackedVector2Array([outline[6], outline[5], outline[3], outline[2]]), court, eave)
	# Largest stack groups on the street ridge. The smaller pots follow with the facade.
	for u: float in [3.5, 10.3, 17.5, 25.0]:
		_lbox(u, -6.65, 0.64, 0.46, eave + 2.4, eave + 4.35, BRESLAUER_WALL.darkened(0.24))
	_breslauer_gornoslaska(width)
	for i in court.size():
		var a := court[i]
		var b := court[(i + 1) % court.size()]
		var span := kit_front_out(a, b, -_out(court, a, b))
		kit_night("public_dark", 17.1)
		var centres := _spread(0.65, span - 0.65, 5 if i % 2 == 0 else 4)
		kit_panes(centres, [_g + 4.92, _g + 8.59, _g + 12.38, _g + 14.87],
				0.92, 1.42, BRESLAUER_GLASS.darkened(0.28))
	_collide(outline)
	_collide(court)


## The street range has paired end windows, two peacocks and a continuous weather canopy.
func _breslauer_gornoslaska(width: float) -> void:
	var wall := BRESLAUER_WALL
	var trim := BRESLAUER_ACCENT.lightened(0.15)
	var frame := BRESLAUER_FRAME
	var cols := kit_rhythm(0.48, width - 0.48, [1.52, 0.82, 1, 1, 1, 1, 1, 0.82, 1.52])
	kit_night("public_dark", 17.1)
	for row in 3:
		var y: float = _g + [5.11, 9.08, 13.11][row]
		var h: float = [2.24, 2.02, 1.96][row]
		var head: int = [Head.HOOD, Head.HOOD, Head.LINTEL][row]
		for i in cols.size():
			var u := cols[i]
			if i == 0 or i == 8:
				kit_casements([u - 0.49, u + 0.49], [y], h, 0.34, frame, BRESLAUER_GLASS,
						Bars.TEE, true, Color.TRANSPARENT)
				_kquad(u - 1.1, u + 1.1, y + h + 0.19, y + h + 0.32, 0.061, trim)
			else:
				kit_tenement_window(u, y, h, 0.51, frame, trim, head, BRESLAUER_GLASS, Bars.TEE)

	# Open iron rails on the high end balconies. The inner groups use the lean screen.
	var iron := frame.darkened(0.4)
	for i: int in [0, 8]:
		kit_balcony(cols[i], _g + 13.04, 1.04, Balcony.IRON, iron, trim, 0.63)
		kit_shade(cols[i] - 1.04, cols[i] + 1.04, _g + 12.77, 0.32, wall)
	for pos: Vector2i in [Vector2i(2, 1), Vector2i(6, 1), Vector2i(2, 0), Vector2i(5, 0)]:
		var u := cols[pos.x]
		var y: float = _g + [5.04, 9.0][pos.y]
		kit_balcony_run(u - 0.93, u + 0.93, y, Rail.SCREEN, iron, trim, 0.63, wall)
	_breslauer_peacock(cols[0], _g + 7.97, 1.0)
	_breslauer_peacock(cols[8], _g + 7.97, -1.0)

	kit_ledge(0.05, width - 0.05, _g + 16.55, 0.31, wall.darkened(0.16), 0.37)
	kit_shade(0.09, width - 0.09, _g + 16.55, 0.27, wall)
	kit_ledge(0.05, width - 0.05, _g + 4.43, 0.22, trim, 0.2)
	var base := wall.lerp(BRESLAUER_ACCENT, 0.36)
	_kquad(0.025, width - 0.025, _g - 0.72, _g + 4.39, 0.025, base)
	kit_ledge(0.05, width - 0.05, _g + 0.49, 0.32, BRESLAUER_ACCENT, 0.085)
	kit_face(0.032)
	kit_gateway(cols[4], _g + 0.89, 2.3, 1.02, trim)
	var vents := kit_rhythm(0.72, width - 0.72, [1.24, 1, 1, 0.8, -1.25, 0.8, 1, 1, 1.24])
	for u in vents:
		_kquad(u - 0.53, u + 0.53, _g + 1.61, _g + 2.4, 0.065, frame)
		_kquad(u - 0.38, u + 0.38, _g + 1.73, _g + 2.29, 0.093, KIT_SHADE)
	var split := cols[4] + 0.64
	kit_face(0.095)
	kit_canopy((0.67 + split) * 0.5, _g + 3.43, (split - 0.67) * 0.5, 1.43, BRESLAUER_ROOF, base)
	kit_canopy((split + width - 0.78) * 0.5, _g + 3.41, (width - 0.98 - split) * 0.5,
			1.31, BRESLAUER_ROOF.lightened(0.07), base)
	for u in _spread(1.15, width - 1.3, 7):
		var wall_at := _w(u, 0.07)
		var canopy_at := _w(u, 1.27)
		_beam(Vector3(wall_at.x, _g + 2.73, wall_at.y), Vector3(canopy_at.x, _g + 3.50, canopy_at.y),
				0.08, frame.darkened(0.25), false)
	kit_face(0.0)


## Low stone relief over each end window pair, with the peacock's neck proud of the tail.
func _breslauer_peacock(u: float, y: float, side: float) -> void:
	var stone := BRESLAUER_ACCENT.lightened(0.2)
	var breast := u + side * 0.24
	for k in 7:
		var a := PI * (0.10 + 0.8 * k / 7.0)
		var b := a + PI * 0.8 / 7.0
		var m := (a + b) * 0.5
		_ktri(breast, y, breast + side * cos(a) * 0.72, y + sin(a) * 0.77,
				breast + side * cos(m) * 0.88, y + sin(m) * 0.93, 0.14, stone)
		_ktri(breast, y, breast + side * cos(m) * 0.88, y + sin(m) * 0.93,
				breast + side * cos(b) * 0.72, y + sin(b) * 0.77, 0.14, stone.lightened(0.14))
	var p := _w(breast, 0.14)
	var q := _w(breast - side * 0.25, 0.22)
	_beam(Vector3(p.x, y, p.y), Vector3(q.x, y + 0.63, q.y), 0.19, stone.lightened(0.28), false)
	_lbox(breast - side * 0.25, 0.22, 0.12, 0.08, y + 0.58, y + 0.78, stone.lightened(0.26))


func _breslauer_roof(outer: PackedVector2Array, court: PackedVector2Array, eave: float) -> void:
	var ridge := PackedVector3Array()
	for i in outer.size():
		var corner := _local(outer[i])
		var inner := _local(court[i])
		# The long street ridge reaches almost to the party walls.
		var p := _w(lerpf(corner.x, inner.x, 0.24 if i < 2 else 0.51), lerpf(corner.y, inner.y, 0.51))
		ridge.append(Vector3(p.x, eave + (3.4 if i < 2 else 2.6), p.y))
	var rear_drop := PackedFloat32Array([0.0, 0.0, 1.05, 1.05, 0.0, 0.0])
	for i in outer.size():
		var j := (i + 1) % outer.size()
		var outer_a := Vector3(outer[i].x, eave, outer[i].y)
		var outer_b := Vector3(outer[j].x, eave, outer[j].y)
		var court_a := Vector3(court[i].x, eave, court[i].y)
		var court_b := Vector3(court[j].x, eave, court[j].y)
		# The flank widths taper into the street ridge. Short faces keep that change gradual.
		var breaks := PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
		if i == 0:
			breaks = PackedFloat32Array([0.0, 0.33, 0.40, 0.56, 0.63, 1.0])
		elif i == 2:
			breaks = PackedFloat32Array([0.0, 0.26, 0.36, 0.64, 0.74, 1.0])
		for k in breaks.size() - 1:
			var t0 := breaks[k]
			var t1 := breaks[k + 1]
			var r0 := ridge[i].lerp(ridge[j], t0)
			var r1 := ridge[i].lerp(ridge[j], t1)
			if i == 2:
				# A lower central bay in the rear wing.
				r0.y -= rear_drop[k]
				r1.y -= rear_drop[k + 1]
			var pitch_col := BRESLAUER_ROOF.lightened(0.32) if i == 0 and (k == 1 or k == 3) else BRESLAUER_ROOF
			_breslauer_pitch(outer_a.lerp(outer_b, t0), outer_a.lerp(outer_b, t1), r1, r0, pitch_col)
			_breslauer_pitch(court_a.lerp(court_b, t0), court_a.lerp(court_b, t1), r1, r0, BRESLAUER_ROOF.darkened(0.06))


func _breslauer_pitch(a: Vector3, b: Vector3, c: Vector3, d: Vector3, colour: Color) -> void:
	# The irregular eave and the stepped rear ridge can leave non-planar quads.
	var n0 := (b - a).cross(c - a).normalized()
	var n1 := (c - a).cross(d - a).normalized()
	var uv := Vector2(-1.0, -1.0)
	_tri(a, b, c, n0 if n0.y > 0.0 else -n0, colour, uv, uv, uv, -1.0)
	_tri(a, c, d, n1 if n1.y > 0.0 else -n1, colour, uv, uv, uv, -1.0)


# --- Torwar II (docs/landmarks/specs/torwar2.md) --------------------------------------------

const TORWAR2_WALL := Color("#c4c2b9")
const TORWAR2_BASE := Color("#a06353")
const TORWAR2_HALL := Color("#565964")
const TORWAR2_ROOF := Color("#a35f62")
const TORWAR2_DECK := Color("#99575a")
const TORWAR2_MONITOR := Color("#4e5b69")
const TORWAR2_FRAME := Color("#41536b")
const TORWAR2_GLASS := Color("#738291")
const TORWAR2_RIM_HEIGHT := 9.1
const TORWAR2_RIDGE_U := 34.6


## The ground shell follows the named outline. The red deck wraps three sides of the tall rink.
func _build_torwar2(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(ring[0], ring[1])
	var ledge := _g + 5.2
	var base := _g + 3.2
	var rim := _g + TORWAR2_RIM_HEIGHT
	var upper := ring.duplicate()
	# The eastern part of the south base projects past the upper face.
	upper[5] = _w(_local(ring[6]).x, _local(ring[4]).y)
	for i in ring.size():
		var next := (i + 1) % ring.size()
		var hall_edge := i in [0, 1, 13]
		var out := _out(ring, ring[i], ring[next])
		_wall(ring[i], ring[next], _g - 0.8, base, out,
				TORWAR2_HALL if hall_edge else TORWAR2_BASE)
		_wall(ring[i], ring[next], base, ledge, out, TORWAR2_HALL if hall_edge else TORWAR2_WALL)
		_wall(upper[i], upper[next], ledge, rim, _out(upper, upper[i], upper[next]),
				TORWAR2_HALL if hall_edge else TORWAR2_WALL)
	_cap(PackedVector2Array([ring[4], ring[5], ring[6], upper[5]]), ledge, TORWAR2_DECK)
	var southwest := _w(0.58, 41.9)
	var southeast := _w(69.32, 41.9)
	var deck := PackedVector2Array([ring[13], ring[12], ring[11], ring[10], ring[9], ring[8],
			ring[7], ring[6], upper[5], ring[4], ring[3], ring[2], southeast, southwest])
	_cap(deck, rim, TORWAR2_DECK)
	_torwar2_hall(PackedVector2Array([ring[0], _w(TORWAR2_RIDGE_U, 0.0), ring[1],
			southeast, _w(TORWAR2_RIDGE_U, 41.9), southwest]))
	_torwar2_skylight()
	for at: Vector3 in [Vector3(-8.25, 19.0, 0.85), Vector3(-7.55, 30.0, 0.38),
			Vector3(10.5, 44.26, 0.65), Vector3(20.3, 45.47, 0.48), Vector3(38.9, 44.4, 0.66),
			Vector3(71.8, 23.0, 0.74), Vector3(72.9, 25.6, 1.26), Vector3(72.0, 28.3, 0.95)]:
		kit_chimney(at.x, at.y, rim - 0.02, at.z, Color("#88888a"), 1.1)
	_collide(ring)
	pocket_rings.append(ring)
	_torwar2_access()
	_torwar2_south(ring, upper)
	_torwar2_returns(ring)


## The two broad planes rise gently southward as well as towards the ridge.
func _torwar2_roof_point(plan: Vector2) -> Vector3:
	var at := _local(plan)
	var across := 0.55 * (1.0 - absf(at.x - TORWAR2_RIDGE_U) / 36.0)
	return Vector3(plan.x, _g + 13.3 + at.y * 0.05 + across, plan.y)


func _torwar2_hall(walls: PackedVector2Array) -> void:
	var roof_plan := _lpoly([[-1.55, -0.7], [TORWAR2_RIDGE_U, -0.7], [71.9, -0.7],
			[71.9, 43.0], [TORWAR2_RIDGE_U, 43.0], [-1.55, 43.0]])
	var eaves := PackedVector3Array()
	for at: Vector2 in roof_plan:
		eaves.append(_torwar2_roof_point(at))
	var rim := _g + TORWAR2_RIM_HEIGHT
	for i in walls.size():
		var next := (i + 1) % walls.size()
		var a := walls[i]
		var b := walls[next]
		var top_a := _torwar2_roof_point(a) - Vector3.UP * 0.26
		var top_b := _torwar2_roof_point(b) - Vector3.UP * 0.26
		var out := _out(walls, a, b)
		_quad(Vector3(a.x, rim, a.y), Vector3(b.x, rim, b.y), top_b, top_a,
				Vector3(out.x, 0.0, out.y), TORWAR2_HALL)
		var lip_a := eaves[i] - Vector3.UP * 0.23
		var lip_b := eaves[next] - Vector3.UP * 0.23
		_quad(top_a, top_b, lip_b, lip_a, Vector3.DOWN, TORWAR2_HALL.darkened(0.28))
		var edge_out := _out(roof_plan, roof_plan[i], roof_plan[next])
		_quad(lip_a, lip_b, eaves[next], eaves[i], Vector3(edge_out.x, 0.0, edge_out.y), TORWAR2_ROOF.darkened(0.23))
	for i in 2:
		var a := eaves[i]
		var b := eaves[i + 1]
		var c := eaves[4 - i]
		var d := eaves[5 - i]
		var colour := TORWAR2_ROOF if i == 0 else TORWAR2_ROOF.darkened(0.035)
		_quad(a, b, c, d, (c - a).cross(b - a).normalized(), colour)


## One low pitched roof monitor, with its ends clear of the main eaves.
func _torwar2_skylight() -> void:
	var north := 4.5
	var south := 35.5
	var west := TORWAR2_RIDGE_U - 2.25
	var east := TORWAR2_RIDGE_U + 2.25
	var curb := _lpoly([[west, north], [east, north], [east, south], [west, south]])
	var cap := PackedVector3Array()
	for at: Vector2 in curb:
		cap.append(_torwar2_roof_point(at) + Vector3.UP * 0.40)
	for i in curb.size():
		var next := (i + 1) % curb.size()
		var out := _out(curb, curb[i], curb[next])
		_quad(cap[i] - Vector3.UP * 0.54, cap[next] - Vector3.UP * 0.54, cap[next], cap[i],
				Vector3(out.x, 0.0, out.y), TORWAR2_MONITOR)
	var apex_north := _torwar2_roof_point(_w(TORWAR2_RIDGE_U, north)) + Vector3.UP * 1.9
	var apex_south := _torwar2_roof_point(_w(TORWAR2_RIDGE_U, south)) + Vector3.UP * 1.9
	var cross := Vector3(_b.x, 0.0, _b.y)
	var uv := Vector2(-1.0, -1.0)
	_tri(cap[0], cap[1], apex_north, -cross, TORWAR2_MONITOR, uv, uv, uv, -1.0)
	_tri(cap[3], cap[2], apex_south, cross, TORWAR2_MONITOR, uv, uv, uv, -1.0)
	var west_normal := (apex_south - cap[0]).cross(apex_north - cap[0]).normalized()
	var east_normal := (cap[2] - apex_north).cross(cap[1] - apex_north).normalized()
	for i in 8:
		var t := float(i) / 8.0
		var next := float(i + 1) / 8.0
		var a := apex_north.lerp(apex_south, t)
		var b := apex_north.lerp(apex_south, next)
		var colour := TORWAR2_MONITOR.lightened(0.055) if i % 2 == 0 else TORWAR2_MONITOR
		_quad(cap[0].lerp(cap[3], t), a, b, cap[0].lerp(cap[3], next), west_normal, colour)
		_quad(a, cap[1].lerp(cap[2], t), cap[1].lerp(cap[2], next), b, east_normal, colour)


## The stair runs between the pale side walls to the covered upper landing.
func _torwar2_access() -> void:
	var stair := _lrect(Rect2(21.5, 48.05, 11.0, 5.1))
	var foot := _g - 0.8
	var landing := _g + 4.3
	var heights := [_g + 0.25, landing, landing, _g + 0.25]
	var top := PackedVector3Array()
	for i in stair.size():
		top.append(Vector3(stair[i].x, heights[i], stair[i].y))
	for i in stair.size():
		if i == 1:
			continue  # this end meets the landing block
		var next := (i + 1) % stair.size()
		var out := _out(stair, stair[i], stair[next])
		_quad(Vector3(stair[i].x, foot, stair[i].y), Vector3(stair[next].x, foot, stair[next].y),
				top[next], top[i], Vector3(out.x, 0.0, out.y), TORWAR2_WALL)
	var rise_normal := Vector3(-_a.x, 0.0, -_a.y)
	var steps := 22
	for i in steps:
		var from := float(i) / steps
		var to := float(i + 1) / steps
		var left := top[0].lerp(top[1], from)
		var right := top[3].lerp(top[2], from)
		var next_left := top[0].lerp(top[1], to)
		var next_right := top[3].lerp(top[2], to)
		var tread_left := Vector3(next_left.x, left.y, next_left.z)
		var tread_right := Vector3(next_right.x, right.y, next_right.z)
		_quad(left, tread_left, tread_right, right, Vector3.UP, TORWAR2_BASE)
		if i + 1 < steps:  # the landing block already closes the top riser
			_quad(tread_left, next_left, next_right, tread_right, rise_normal, TORWAR2_BASE.darkened(0.25))
	var platform := _lrect(Rect2(32.5, 48.05, 5.6, 5.1))
	_prism(platform, foot, landing, TORWAR2_WALL, TORWAR2_BASE)
	_collide_span(stair, foot, landing)
	_collide_span(platform, foot, landing)
	var canopy := _lrect(Rect2(32.2, 47.8, 6.2, 6.0))
	_prism(canopy, _g + 6.73, _g + 7.0, TORWAR2_MONITOR, Color.TRANSPARENT)
	_soffit(canopy, _g + 6.73, TORWAR2_MONITOR)
	for i in 6:
		var strip := _lrect(Rect2(32.2, 47.8 + float(i), 6.2, 1.0))
		_cap(strip, _g + 7.0, Color("#8999a9") if i % 2 == 0 else Color("#798996"))
	var metal := Color("#784d48")
	var rail_v := 52.99
	for u: float in [21.68, 23.45, 25.25, 27.05, 28.85, 30.65, 32.5, 34.9, 37.9]:
		var y := lerpf(heights[0], landing, clampf((u - 21.5) / 11.0, 0.0, 1.0))
		var p := _w(u, rail_v)
		_beam(Vector3(p.x, y - 0.09, p.y), Vector3(p.x, y + 0.86, p.y), 0.09, metal, false)
	var start := _w(21.68, rail_v)
	var corner := _w(32.5, rail_v)
	var end := _w(37.9, rail_v)
	var rail_top := landing + 0.86
	_beam(Vector3(start.x, heights[0] + 0.93, start.y), Vector3(corner.x, rail_top, corner.y), 0.14, metal, false)
	_beam(Vector3(corner.x, rail_top, corner.y), Vector3(end.x, rail_top, end.y), 0.14, metal, false)
	for u: float in [32.64, 37.94]:
		var p := _w(u, 52.73)
		_beam(Vector3(p.x, landing - 0.04, p.y), Vector3(p.x, _g + 6.79, p.y), 0.19, TORWAR2_FRAME, false)


## Follow the steps in the south wall so the pale upper row reads across the entrance break.
func _torwar2_south(ring: PackedVector2Array, upper: PackedVector2Array) -> void:
	var g := _g
	var rim := g + TORWAR2_RIM_HEIGHT
	var width := kit_front(ring[11], ring[9])
	kit_face(0.045)
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	kit_casements(kit_rhythm(0.42, width - 0.48, [-1.8, 1, 1, 1]), [g + 5.78],
			1.60, 0.83, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION)
	for u: float in kit_rhythm(0.25, width - 0.22, [1, 1, 1]):
		kit_gateway(u, g - 0.06, 2.72, 1.85, TORWAR2_HALL, false)
	kit_shade(0.18, width - 0.18, rim, 0.34, TORWAR2_WALL)

	width = kit_front(ring[8], ring[7])
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	var bays := kit_rhythm(0.32, width - 0.27, [0.8, 0.8, -0.46, 1, 1, 1, 1, -0.9, 1, -2.3])
	kit_casements(bays, [g + 5.74], 1.52, 0.74, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION)
	kit_casements(bays.slice(0, 5), [g + 1.32], 1.22, 0.58, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE, false)
	for u: float in [(bays[1] + bays[2]) * 0.5, (bays[5] + bays[6]) * 0.5]:
		kit_lesenes(u, u, g + 0.08, rim - 0.40, 1, TORWAR2_HALL, 0.20)
	kit_shade(0.06, width - 0.06, rim, 0.34, TORWAR2_WALL)

	width = kit_front(ring[7], ring[6])
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	kit_shopfront(1.66, g + 4.29, g + 6.55, 1.42, TORWAR2_FRAME, TORWAR2_GLASS, TORWAR2_WALL)
	bays = kit_rhythm(0.0, width - 0.18, [-2.45, 0.55, 0.55, 0.55, -0.68, 1, 1, -0.26])
	kit_casements(bays.slice(0, 3), [g + 6.62], 0.72, 0.47, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE, false)
	kit_casements(bays.slice(3), [g + 5.71], 1.77, 0.76, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION)
	kit_casements(bays.slice(3), [g + 1.16], 1.35, 0.61, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE, false)
	var joint := (bays[2] + bays[3]) * 0.5
	kit_lesenes(joint, joint, g + 0.07, rim - 0.40, 1, TORWAR2_HALL, 0.22)
	kit_shade(0.06, width - 0.06, rim, 0.34, TORWAR2_WALL)

	width = kit_front(upper[5], upper[4])
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	bays = kit_rhythm(0.38, width - 0.35, [1, 1, -0.65, 1, 1, 1, 1])
	kit_casements(bays, [g + 6.42], 1.51, 0.82, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION)
	kit_shade(0.10, width - 0.10, rim, 0.34, TORWAR2_WALL)

	width = kit_front(ring[6], ring[5])
	kit_night("public_dark", 5.2)
	var doors := kit_rhythm(1.08, 5.38, [1, 1, 1])
	kit_lesenes(0.94, 5.52, g + 0.03, g + 3.18, 1, TORWAR2_FRAME, 4.58)
	for u: float in doors:
		kit_lobby(u - 0.62, u + 0.62, 2.97, Color("#a49b8b"), true)
	kit_shade(0.11, width - 0.12, g + 5.19, 0.40, TORWAR2_WALL)
	bays = kit_rhythm(5.74, width - 0.4, [1, 0.8, -0.6, 1, 1, 1])
	kit_casements(bays, [g + 1.28], 1.40, 0.71, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE)


## The service wings have their own rhythms. The high rear wall is blind.
func _torwar2_returns(ring: PackedVector2Array) -> void:
	var g := _g
	var rim := g + TORWAR2_RIM_HEIGHT
	var width := kit_front(ring[12], ring[11])
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	var bays := kit_rhythm(0.55, width - 0.55, [1, 1, 1, 1, -0.6, 1, 1, 1, -1.6, 1, 1, 1])
	kit_casements(bays, [g + 5.67], 1.43, 0.71, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE)
	kit_casements([bays[0], bays[3], bays[5], bays[8]], [g + 1.41],
			1.25, 0.62, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE, false)
	var door := (bays[6] + bays[7]) * 0.5
	kit_door(door, g + 0.05, 3.01, 0.88, TORWAR2_HALL, TORWAR2_FRAME)
	kit_casement(door, g + 4.96, 2.7, 0.82, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION, false)
	kit_shade(0.10, width - 0.1, rim, 0.34, TORWAR2_WALL)

	width = kit_front(ring[4], ring[3])
	kit_night("public_dark", TORWAR2_RIM_HEIGHT)
	bays = kit_rhythm(0.58, width - 0.62, [1, 1, 1, -1.5, 1, 1, 1, 1])
	kit_casements(bays, [g + 5.63], 1.55, 0.75, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE)
	kit_casements([bays[0], bays[4], bays[6]], [g + 1.45],
			1.27, 0.66, TORWAR2_FRAME, TORWAR2_GLASS, Bars.NONE, false)
	door = (bays[2] + bays[3]) * 0.5
	kit_door(door, g + 0.05, 3.0, 0.91, TORWAR2_HALL, Color("#456276"))
	kit_casement(door, g + 4.83, 2.85, 0.92, TORWAR2_FRAME, TORWAR2_GLASS, Bars.MULLION, false)
	kit_shade(0.10, width - 0.1, rim, 0.34, TORWAR2_WALL)


# --- Desa Unicum (docs/landmarks/specs/desa_unicum.md) -----------------------------------------

const DESA_ORIGIN := Vector2(135.1, 1118.5)
const DESA_NORTH_END := Vector2(156.0, 1112.8)
const DESA_WALL := Color("#586467")  # The recessed gallery reads blue-grey under the concrete rim.
const DESA_COURT := Color("#4f5353")
const DESA_RIM := Color("#deded5")
const DESA_FRAME := Color("#979c9c")
const DESA_GLASS := Color("#697b7c")
const DESA_TURF := Color("#607850")
const DESA_MARGIN := Color("#85835e")
const DESA_PIEKNA_BAYS := [2, 2, 3, 2, 2]
const DESA_LENNONA_BAYS := [2, 2, 2, 2, 2, 2, 2, -1, 2, 2, 1, 1]


func _find_desa_unicum() -> void:
	var outline := _landmark("Desa Unicum")
	if outline.size() >= 3:
		_add_site("desa_unicum", [outline])
		sites[-1]["quiet"] = true


## The roof starts behind the entrance moat. Its long, shallow plane reaches the high park ground.
func _build_desa_unicum() -> void:
	kit_front(DESA_ORIGIN, DESA_NORTH_END)
	var entrance := _w(10.75, 0.0)
	_g = map.terrain_height(entrance.x, entrance.y)
	_mode = M_STONE
	var roof := PackedVector2Array([
		Vector2(-0.39, 5.60), Vector2(22.01, 5.60), Vector2(15.33, 54.76),
		Vector2(14.06, 55.25), Vector2(7.73, 55.28), Vector2(6.43, 54.72)])
	var gallery := _inset_ring(roof, 0.65)
	var turf := PackedVector2Array([
		Vector2(2.15, 11.30), Vector2(19.55, 11.30), Vector2(15.80, 39.40), Vector2(5.95, 39.40)])
	var well := PackedVector2Array([
		Vector2(14.20, 11.30), Vector2(19.35, 11.30), Vector2(19.35, 18.80),
		Vector2(17.20, 18.80), Vector2(17.20, 17.10), Vector2(14.20, 17.10)])

	var lower := PackedVector2Array()
	var collision := PackedVector2Array()
	for p in _inset_ring(gallery, 0.22):
		lower.append(_wl(p))
	for p in gallery:
		collision.append(_wl(p))
	_prism(lower, _g - 3.8, _g - 0.08, DESA_COURT, Color.TRANSPARENT)
	_cap(collision, _g - 0.08, DESA_COURT)
	for i in roof.size():
		var j := (i + 1) % roof.size()
		var o := _out(roof, roof[i], roof[j])
		var normal := Vector3(_a.x * o.x + _b.x * o.y, 0.0, _a.y * o.x + _b.y * o.y)
		var a := _desa_roof_point(gallery[i], -0.60)
		var b := _desa_roof_point(gallery[j], -0.60)
		_quad(Vector3(a.x, _g - 0.08, a.z), Vector3(b.x, _g - 0.08, b.z), b, a, normal, DESA_WALL)
		var outer_a := _desa_roof_point(roof[i], -0.60)
		var outer_b := _desa_roof_point(roof[j], -0.60)
		_quad(outer_a, outer_b, _desa_roof_point(roof[j]), _desa_roof_point(roof[i]), normal, DESA_RIM)
		_quad(outer_a, a, b, outer_b, Vector3.DOWN, DESA_RIM.darkened(0.3))
	_desa_roof_deck(roof, turf, well)
	_collide_span(collision, _g - 3.8, _g + 4.25)

	# The moat floor is visible in isolation. The coarser city terrain fills the cut.
	var north_court := _lpoly([[0.42, 0.25], [21.15, 0.25], [21.15, 6.42], [0.42, 6.42]])
	_cap(north_court, _g - 3.0, DESA_COURT.darkened(0.12))
	for i in [0, 1, 3]:
		var a := north_court[i]
		var b := north_court[(i + 1) % north_court.size()]
		_wall(a, b, _g - 3.0, _g + 0.12, -_out(north_court, a, b), DESA_COURT)
	_ubox(8.05, 13.45, 0.25, 6.44, _g + 0.10, _g + 0.73, DESA_RIM.darkened(0.28))
	var bridge := _urect(8.10, 13.40, 0.40, 6.28)
	_desa_fronts(collision, lower, bridge)


func _desa_fronts(gallery: PackedVector2Array, lower: PackedVector2Array, bridge: PackedVector2Array) -> void:
	var g := _g
	var width := kit_front_out(gallery[0], gallery[1], _out(gallery, gallery[0], gallery[1]))
	kit_night("public_dark", 4.8)
	var bays := _desa_gallery_groups(width - 0.26, 0.26, DESA_PIEKNA_BAYS, g + 0.40, g + 3.66, [1, 3], 2)
	kit_shade(0.12, width - 0.12, g + 4.13, 0.34, DESA_WALL)
	kit_face(0.11)
	for bay in [0, 1, 3, 4]:
		kit_lesenes(bays[bay], bays[bay], g + 1.19, g + 3.40, 1, DESA_COURT.lightened(0.24), 0.87)
	kit_face(0.0)
	for offset in [-1.10, 1.10]:
		var door: float = bays[2] + offset
		kit_shopfront(door, g + 0.74, g + 3.02, 1.0, DESA_FRAME, DESA_GLASS, DESA_COURT)
		_g = g + 0.76
		kit_lobby(door + 0.45, door + 0.90, 2.16, Color("#7d7465"), true)
		_g = g + 1.10
		kit_lobby(door - 0.88, door + 0.34, 1.82, Color("#7d7465"), true)
		_g = g

	width = kit_front_out(gallery[1], gallery[2], _out(gallery, gallery[1], gallery[2]))
	kit_night("public_dark", 4.8)
	_desa_gallery_groups(width - 0.25, 0.25, DESA_LENNONA_BAYS, g + 0.36, g + 3.49, [1, 4])
	kit_shade(0.12, width - 0.12, g + 3.83, 0.25, DESA_WALL)

	width = kit_front_out(gallery[5], gallery[0], _out(gallery, gallery[5], gallery[0]))
	kit_night("public_dark", 4.8)
	_desa_gallery_groups(0.28, width * 0.80, [12], g + 0.36, g + 3.55, [])
	kit_shade(0.16, width - 0.16, g + 3.83, 0.19, DESA_WALL)

	width = kit_front_out(lower[0], lower[1], _out(lower, lower[0], lower[1]))
	kit_night("public_dark", 4.8)
	var court_bays := _spread(0.48, width - 0.48, 14)
	for i in court_bays.size():
		var u: float = court_bays[i]
		kit_panes([u], [g - 2.58], 1.04, 1.97, DESA_GLASS.darkened(0.26), 0.055, false)
		if i == 4 or i == 9:
			_g = g - 2.38
			kit_lobby(u - 0.45, u + 0.45, 1.67, Color("#655f55"), true)
			_g = g
	kit_shade(0.12, width - 0.12, g - 0.15, 0.35, DESA_COURT)

	for i in [1, 3]:
		var j: int = (i + 1) % 4
		width = kit_front_out(bridge[i], bridge[j], _out(bridge, bridge[i], bridge[j]))
		kit_lesenes(0.10, width - 0.10, g + 0.71, g + 1.70, 5, DESA_FRAME, 0.07)
		kit_ledge(0.10, width - 0.10, g + 1.70, 0.06, DESA_FRAME, 0.055)


## Frame each measured group of tall panes, with a wider joint at the blind Lennona pier.
## A few display panes behind the entrance stay active around the closing lobby glass.
func _desa_gallery_groups(u0: float, u1: float, rhythm: Array, y0: float, y1: float,
		lit_groups: Array, door_group := -1) -> Array[float]:
	var centres := kit_rhythm(u0, u1, rhythm)
	var units := 0.0
	for weight: int in rhythm:
		units += absf(weight)
	var unit := absf(u1 - u0) / units
	var index := 0
	for count: int in rhythm:
		if count < 0:
			continue
		if index != door_group:
			var centre := centres[index]
			var span := unit * count - 0.18
			var lo := centre - span * 0.5
			var hi := centre + span * 0.5
			var panes := _spread(lo, hi, count)
			for pane in panes.size():
				kit_panes([panes[pane]], [y0], span / count - 0.08, y1 - y0, DESA_GLASS,
						0.055, pane == 0 and index in lit_groups)
			kit_face(0.06)
			kit_lesenes(lo - 0.045, hi + 0.045, y0, y1, count + 1, DESA_FRAME, 0.09)
			kit_face(0.0)
		index += 1
	return centres


## Convert a point on the planted plane, or a parallel face at a roof-relative offset.
func _desa_roof_point(p: Vector2, offset := 0.0) -> Vector3:
	var at := _wl(p)
	var height := lerpf(4.8, 4.45, (p.y - 5.6) / 49.68)
	return Vector3(at.x, _g + height + offset, at.y)


func _desa_roof_deck(roof: PackedVector2Array, turf: PackedVector2Array, well: PackedVector2Array) -> void:
	var lip := _inset_ring(roof, 0.55)
	var opening := _inset_ring(well, 0.20)
	for rim: Array in [[roof, lip], [well, opening]]:
		var outer: PackedVector2Array = rim[0]
		var inner: PackedVector2Array = rim[1]
		for i in outer.size():
			var j := (i + 1) % outer.size()
			_quad(_desa_roof_point(outer[i]), _desa_roof_point(outer[j]),
					_desa_roof_point(inner[j]), _desa_roof_point(inner[i]), Vector3.UP, DESA_RIM)

	# Split through the roof well and at the two pale strips across the turf.
	var cuts := PackedFloat32Array([4.0, 11.30, 11.53, 14.0, 39.17, 39.40, 57.0])
	for i in cuts.size() - 1:
		var strip := PackedVector2Array([
			Vector2(-1.0, cuts[i]), Vector2(23.0, cuts[i]),
			Vector2(23.0, cuts[i + 1]), Vector2(-1.0, cuts[i + 1])])
		var grass := Geometry2D.intersect_polygons(turf, strip)
		var colour := DESA_RIM.darkened(0.08) if i == 1 or i == 4 else DESA_TURF
		for panel in Geometry2D.intersect_polygons(lip, strip):
			var margins: Array[PackedVector2Array] = [panel]
			for planted in grass:
				margins = Geometry2D.clip_polygons(panel, planted)
				for piece in Geometry2D.clip_polygons(planted, well):
					_desa_roof_surface(piece, colour)
			for margin in margins:
				for piece in Geometry2D.clip_polygons(margin, well):
					_desa_roof_surface(piece, DESA_MARGIN)

	for i in opening.size():
		var j := (i + 1) % opening.size()
		var o := -_out(opening, opening[i], opening[j])
		var normal := Vector3(_a.x * o.x + _b.x * o.y, 0.0, _a.y * o.x + _b.y * o.y)
		_quad(_desa_roof_point(opening[i], -1.15), _desa_roof_point(opening[j], -1.15),
				_desa_roof_point(opening[j]), _desa_roof_point(opening[i]), normal, DESA_COURT)
	_desa_roof_surface(opening, DESA_COURT.darkened(0.23), -1.15)
	_ubox(15.1, 18.5, 12.0, 15.2, _g + 3.51, _g + 4.38, Color("#867e71"))


func _desa_roof_surface(poly: PackedVector2Array, colour: Color, offset := 0.0) -> void:
	var tris := Geometry2D.triangulate_polygon(poly)
	var uv := Vector2(-1.0, -1.0)
	for i in range(0, tris.size(), 3):
		_tri(_desa_roof_point(poly[tris[i]], offset), _desa_roof_point(poly[tris[i + 1]], offset),
				_desa_roof_point(poly[tris[i + 2]], offset), Vector3.UP, colour, uv, uv, uv, -1.0)


# --- The ibis hotels at Zagórna (docs/landmarks/specs/ibis_styles.md and ibis_budget.md) -------

## Pale render and graphite base from the finished hotel's Zagórna street views.
const IBIS_STYLES_WALL := Color("#dddcd5")
const IBIS_STYLES_BASE := Color("#45484d")
const IBIS_STYLES_FRAME := Color("#1d242b")
const IBIS_STYLES_GLASS := Color("#667b88")
const IBIS_STYLES_ROOF := Color("#696b6c")
const IBIS_STYLES_DECK := 19.6
const IBIS_STYLES_GREEN := Color("#69f451")
const IBIS_STYLES_RHYTHMS := [
	[-0.7, 1, 1, 1, 1, 1, 1, 1, -0.8, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.5],
	[-0.5, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1, -0.5],
	[-0.4, 1, 1, 1, 1, -0.4],
]

## Cool plaster and flat roof from the Budget hotel's 3D top and orbit views.
const IBIS_BUDGET_WALL := Color("#d7d6d0")
const IBIS_BUDGET_BASE := Color("#818991")
const IBIS_BUDGET_FRAME := Color("#444b52")
const IBIS_BUDGET_GLASS := Color("#637682")
const IBIS_BUDGET_ROOF := Color("#545557")
const IBIS_BUDGET_DECK := 19.0
const IBIS_BUDGET_CYAN := Color("#54bbfa")
const IBIS_BUDGET_COURT := [-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.7]
const IBIS_BUDGET_RIVER := [-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.3, 1, 1, -0.6, 1, 1, -0.5]


## The concave Styles footprint's vertex average is in its courtyard.
func _find_ibis_hotels() -> void:
	var styles := _landmark("Ibis Styles")
	if styles.size() >= 3:
		var c := _centre(styles)
		_add_site("ibis_styles", [styles, _square(c, 0.5)])
		sites[-1]["replaces_photo_front"] = "b6853"
	var budget := _landmark("Ibis Budget Warszawa Centrum")
	if budget.size() >= 3:
		_add_site("ibis_budget", [budget])
		sites[-1]["replaces_photo_front"] = "b2068"


## The two arms share a roof. The narrow northwest end adjoins the Sawicki tenement.
func _build_ibis_styles(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	var base := ring.duplicate()
	var recess := (ring[0] - ring[1]).normalized() * 0.45
	base[1] += recess
	base[2] += recess
	var first_floor := _g + 3.6
	var deck := _g + IBIS_STYLES_DECK
	_prism(base, _g - 0.85, first_floor, IBIS_STYLES_BASE, Color.TRANSPARENT)
	_prism(ring, first_floor, deck, IBIS_STYLES_WALL, IBIS_STYLES_ROOF)
	_soffit(PackedVector2Array([ring[1], ring[2], base[2], base[1]]), first_floor,
			IBIS_STYLES_BASE)
	_parapet(ring, deck, 0.35, IBIS_STYLES_WALL)
	_strip(_ring_out(ring, -0.24), ring, deck + 0.35, IBIS_STYLES_WALL)
	_collide(base)
	_ibis_styles_fronts(ring, base)


## Stagger the joins in the graphite fields while keeping the five guest floors level.
func _ibis_styles_fronts(ring: PackedVector2Array, base: PackedVector2Array) -> void:
	var rows := [_g + 4.25, _g + 7.45, _g + 10.65, _g + 13.85, _g + 17.05]
	for side in IBIS_STYLES_RHYTHMS.size():
		var a := ring[side]
		var b := ring[side + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid", IBIS_STYLES_DECK)
		var bays := kit_rhythm(0.45, width - 0.5, IBIS_STYLES_RHYTHMS[side])
		for i in bays.size():
			var u := bays[i]
			for row in range(-(i % 2), rows.size(), 2):
				var low := _g + maxf(3.91, 3.91 + row * 3.2)
				var high := _g + minf(19.15, 3.49 + (row + 2) * 3.2)
				kit_lesenes(u, u, low, high, 1, IBIS_STYLES_BASE, 1.75)
				if (side == 0 and i < 4) or (side == 1 and i >= bays.size() - 2):
					var at := u - 0.70
					kit_edge_line(Vector2(at, low + 0.11), Vector2(at, high - 0.11),
							IBIS_STYLES_GREEN, 0.21)
		kit_casements(bays, rows, 1.63, 0.675, IBIS_STYLES_FRAME, IBIS_STYLES_GLASS, Bars.NONE, false)
		if side == 1:
			_ibis_letters(width - 3.65, _g + 18.72, 0.119, IBIS_STYLES_GREEN.lightened(0.25))
	# The wide returns line the stepped court. The short step and party wall are blind.
	for face: Vector2i in [Vector2i(3, 6), Vector2i(4, 4), Vector2i(6, 4)]:
		var a := ring[face.x]
		var b := ring[face.x + 1]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_night("hotel_grid", IBIS_STYLES_DECK)
		kit_panes(_spread(0.85, width - 0.85, face.y), rows, 1.36, 1.55, IBIS_STYLES_GLASS)
	_ibis_styles_entrance(base)


## The restaurant wraps the corner. Warm vestibule panes sit below its short graphite canopy.
func _ibis_styles_entrance(base: PackedVector2Array) -> void:
	kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	_ibis_ground_glass(0.55, 15.0, 5, 2.96, IBIS_STYLES_GLASS)
	kit_shade(0.35, 15.2, _g + 3.51, 0.22, IBIS_STYLES_BASE)
	var width := kit_front_out(base[1], base[2], _out(base, base[1], base[2]))
	var entry := width * 0.71
	_ibis_ground_glass(1.1, entry - 2.1, 8, 2.96, IBIS_STYLES_GLASS)
	_ibis_ground_glass(entry + 2.1, width - 0.62, 3, 2.96, IBIS_STYLES_GLASS)
	for shift: float in [-1.24, 0.0, 1.24]:
		kit_lobby(entry + shift - 0.55, entry + shift + 0.55, 2.78, Color("#9e8d78"))
	kit_canopy(entry, _g + 3.19, 1.77, 1.18, IBIS_STYLES_FRAME, IBIS_STYLES_BASE)
	kit_shade(0.85, width - 0.45, _g + 3.54, 0.22, IBIS_STYLES_BASE)


## The tall slab tapers at both ends. Its southeast core and ground floor break that outline.
func _build_ibis_budget(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["zone"][0]
	_g = _ground_under(ring)
	_mode = M_STONE
	kit_front(ring[7], ring[3])
	# The court is on the positive-v side of the long southwest wall.
	var slab := kit_ccw(PackedVector2Array([ring[7], ring[3], ring[0], ring[9]]))
	var base := _lpoly([[0.08, 1.0], [29.9, 1.0], [29.9, -1.6], [63.1, -1.6],
			[55.25, -11.65], [27.3, -12.0], [27.3, -14.24], [-1.9, -14.57]])
	var core := _lrect(Rect2(58.65, -7.55, 6.1, 7.0))
	var shoulder := _lpoly([[-1.9, -14.57], [27.3, -14.24], [27.3, -12.0], [-1.58, -12.0]])
	var first_floor := _g + 3.2
	var deck := _g + IBIS_BUDGET_DECK
	_prism(base, _g - 1.0, first_floor, IBIS_BUDGET_BASE.darkened(0.12), Color.TRANSPARENT)
	_cap(_lrect(Rect2(0.08, 0.0, 29.82, 1.0)), first_floor, IBIS_BUDGET_ROOF)
	_prism(slab, first_floor, deck, IBIS_BUDGET_WALL, IBIS_BUDGET_ROOF)
	_soffit(slab, first_floor, IBIS_BUDGET_BASE.darkened(0.24))
	_prism(shoulder, first_floor, _g + 6.35, IBIS_BUDGET_BASE, IBIS_BUDGET_ROOF.lightened(0.16))
	_prism(core, _g - 1.0, _g + 18.0, IBIS_BUDGET_WALL.darkened(0.19),
			IBIS_BUDGET_ROOF.lightened(0.18))
	_parapet(slab, deck, 0.55, IBIS_BUDGET_WALL)
	_strip(_ring_out(slab, -0.32), slab, deck + 0.55, IBIS_BUDGET_WALL)
	_ibis_budget_roof(deck)
	_collide(base)
	_collide(core)
	_ibis_budget_fronts(ring, shoulder, core)
	_ibis_budget_entrance(base)


## The same river-facing axes continue down onto the projecting grey shoulder.
func _ibis_budget_fronts(ring: PackedVector2Array, shoulder: PackedVector2Array,
		core: PackedVector2Array) -> void:
	var low := _g + 4.18
	var rows := [_g + 7.32, _g + 10.46, _g + 13.60, _g + 16.74]
	var width := kit_front(ring[7], ring[3])
	kit_night("hotel_grid", IBIS_BUDGET_DECK)
	var bays := kit_rhythm(0.50, width - 0.58, IBIS_BUDGET_COURT)
	kit_casements(bays, [low] + rows, 1.23, 0.54, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)
	kit_shade(0.18, width - 0.18, _g + 3.39, 0.18, IBIS_BUDGET_WALL)

	width = kit_front(ring[0], ring[9])
	kit_night("hotel_grid", IBIS_BUDGET_DECK)
	bays = kit_rhythm(0.52, width - 0.54, IBIS_BUDGET_RIVER)
	var shoulder_start := _local(shoulder[1]).x
	var north: Array[Vector2] = []
	var south: Array[float] = []
	for u: float in bays:
		if u > shoulder_start + 0.6:
			north.append(_w(u, 0.0))
		elif u < shoulder_start - 0.6:
			south.append(u)
	kit_casements(bays, rows, 1.23, 0.54, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)
	kit_casements(south, [low], 1.23, 0.54, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)
	_ibis_letters(5.4, _g + 18.63, 0.12, IBIS_BUDGET_CYAN)
	kit_front(shoulder[1], shoulder[0])
	kit_night("hotel_grid", 6.35)
	var columns: Array[float] = []
	for at in north:
		columns.append(_local(at).x)
	kit_casements(columns, [low], 1.16, 0.47, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)

	width = kit_front(ring[9], ring[7])
	kit_night("hotel_grid", IBIS_BUDGET_DECK)
	kit_casements(kit_rhythm(0.6, width - 0.6, [-1.2, 1, 1, -1.2]),
			[low] + rows, 1.23, 0.54, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)
	width = kit_front(ring[3], ring[0])
	kit_night("hotel_grid", IBIS_BUDGET_DECK)
	kit_casements(kit_rhythm(0.75, width - 0.65, [-2.4, 1, -0.6]),
			[low] + rows, 1.23, 0.54, IBIS_BUDGET_FRAME, IBIS_BUDGET_GLASS, Bars.NONE, false)
	width = kit_front_out(core[1], core[2], _out(core, core[1], core[2]))
	kit_lesenes(width * 0.5, width * 0.5, _g + 14.75, _g + 17.16, 1, Color("#405363"), 3.65)
	_ibis_letters(width * 0.5, _g + 15.34, 0.155, IBIS_BUDGET_CYAN)


## The glazed arrival hall takes the north end of the court facade.
func _ibis_budget_entrance(base: PackedVector2Array) -> void:
	var width := kit_front_out(base[0], base[1], _out(base, base[0], base[1]))
	var entry := width * 0.72
	_ibis_ground_glass(0.53, entry - 2.7, 8, 2.63, IBIS_BUDGET_GLASS)
	_ibis_ground_glass(entry + 2.7, width - 0.56, 2, 2.63, IBIS_BUDGET_GLASS)
	for shift: float in [-1.68, 0.0, 1.68]:
		kit_lobby(entry + shift - 0.76, entry + shift + 0.76, 2.73, Color("#a69076"))
	kit_shade(0.32, width - 0.32, _g + 3.17, 0.25, IBIS_BUDGET_BASE)
	for edge: Vector2i in [Vector2i(2, 6), Vector2i(4, 5)]:
		var a := base[edge.x]
		var b := base[edge.x + 1]
		width = kit_front_out(a, b, _out(base, a, b))
		kit_arcade(0.32, width - 0.35, _g + 0.04, _g + 3.14, edge.y, IBIS_BUDGET_BASE,
				IBIS_BUDGET_BASE, IBIS_BUDGET_GLASS.darkened(0.36), false, false)


## Slim wall-coloured mullions separate the dark storefront glass from the lit entrance.
func _ibis_ground_glass(u0: float, u1: float, bays: int, height: float, glass: Color) -> void:
	var pane_width := (u1 - u0) / float(bays) - 0.14
	kit_panes(_spread(u0, u1, bays), [_g + 0.19], pane_width, height, glass, 0.07, false)


## Plain lit name letters are part of the shared building mesh.
func _ibis_letters(centre: float, y: float, pitch: float, colour: Color) -> void:
	const WORD := "IBIS"
	var u := centre - PixelFont.width(WORD) * pitch * 0.5
	for letter in WORD:
		for pixel: Vector2i in PixelFont.pixels(letter):
			var x := u + pixel.x * pitch
			var bottom := y + (PixelFont.BODY + 6 - pixel.y) * pitch
			_kquad(x, x + pitch, bottom, bottom + pitch, 0.16, colour, M_LAMP)
		u += (PixelFont.char_width(letter) + PixelFont.GAP) * pitch


## The long silver duct and dark equipment read as a single line down the membrane.
func _ibis_budget_roof(deck: float) -> void:
	var duct := Color("#aeb2b4")
	var plant := Color("#696c70")
	_cap(_lrect(Rect2(2.5, -3.15, 55.0, 1.4)), deck + 0.04, Color("#805d5d"))
	_prism(_lpoly([[6.4, -9.8], [7.1, -9.8], [7.1, -5.85], [53.5, -5.85],
			[58.1, -4.4], [60.0, -4.4], [60.0, -5.1], [58.2, -5.1],
			[53.6, -6.55], [6.4, -6.55]]), deck, deck + 0.55, duct.darkened(0.24), duct)
	for u: float in [11.8, 17.9, 24.3, 30.7, 37.0, 43.4, 49.7]:
		_lbox(u, -8.2, 1.25, 1.12, deck, deck + 0.68, plant)
	_lbox(3.6, -6.2, 1.5, 1.4, deck, deck + 1.12, plant)
	_lbox(54.3, -4.1, 1.2, 0.65, deck, deck + 0.92, duct)


# --- Pauza Ochota (docs/landmarks/specs/pauza_ochota.md) ---------------------------------------

const PAUZA_WALL := Color("#ddd7cb")
const PAUZA_BASE := Color("#a19b91")
const PAUZA_ROOF := Color("#747575")
const PAUZA_ACCENT := Color("#956c4c")
const PAUZA_FRAME := Color("#484541")
const PAUZA_GLASS := Color("#71818a")
const PAUZA_LOBBY := Color("#978979")


## The Joteyki street bar and two arms enclose three sides of an open garden court.
func _build_pauza_ochota(site: Dictionary) -> void:
	var origin := Vector2(-3026.6, 1586.2)
	kit_front(origin, origin + Vector2(0.9992, 0.040))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var body := _lpoly([[0.0, 0.0], [33.9, 0.0], [34.0, 1.2], [58.7, 1.2], [58.8, 23.0],
		[55.3, 23.0], [55.3, 28.9], [48.5, 28.9], [48.5, 14.7], [46.7, 14.6],
		[46.7, 12.5], [20.2, 12.5], [20.2, 28.9], [10.9, 28.9], [10.9, 24.0],
		[4.0, 24.0], [3.9, 6.0], [0.0, 6.0]])
	var base := _lpoly([[0.0, 0.65], [29.9, 0.65], [29.9, 3.55], [36.0, 3.55], [36.0, 1.65],
		[58.7, 1.65], [58.8, 23.0], [55.3, 23.0], [55.3, 28.9], [48.5, 28.9],
		[48.5, 14.7], [46.7, 14.6], [46.7, 12.5], [20.2, 12.5], [20.2, 28.9],
		[10.9, 28.9], [10.9, 24.0], [4.0, 24.0], [3.9, 6.0], [0.0, 6.0]])
	var upper := _lpoly([[3.1, 2.25], [33.8, 2.25], [34.2, 3.25], [56.4, 3.25],
		[56.4, 20.8], [51.0, 20.8], [51.0, 10.4], [18.1, 10.4], [18.1, 25.8],
		[12.9, 25.8], [12.9, 21.8], [6.2, 21.8], [6.2, 4.1], [3.1, 4.1]])
	_prism(base, _g - 0.9, _g + 4.2, PAUZA_BASE, Color.TRANSPARENT)
	_prism(body, _g + 4.2, _g + 17.0, PAUZA_WALL, PAUZA_ROOF.lightened(0.12))
	_soffit(body, _g + 4.2, PAUZA_BASE)
	_prism(upper, _g + 17.0, _g + 20.3, PAUZA_WALL, PAUZA_ROOF)
	_collide(base)
	# The two flush light strips follow the underside of the signed entrance overhang.
	_mode = M_LAMP
	for u: float in [31.25, 32.55]:
		_soffit(_lrect(Rect2(u - 0.07, 0.50, 0.14, 2.85)), _g + 4.16, Color("#fff0dc"))
	_mode = M_STONE
	_pauza_residential_faces(body, upper)
	_pauza_entry(base)


## The two parts of the Joteyki bar keep an alternating narrow and wide rhythm.
func _pauza_residential_faces(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	var rhythms := {0: [-1, 1, 2, 1, 2, 1, 2, 1], 2: [1, 2, 1, 2, 1, 2, 1],
		6: [1, 2], 7: [1, 2, 2], 10: [2, 1, 2, 1, 2, 1, 2],
		11: [2, 2, 1], 12: [2, 1], 15: [1, 2, 1, 2, 1], 17: [1]}
	var rows := [_g + 4.67, _g + 7.87, _g + 11.07, _g + 14.27]
	for i: int in rhythms:
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		var weights: Array = rhythms[i]
		var stair := i in [7, 11]
		var u0 := 1.65 if i == 7 else 0.5
		var u1 := width - (1.65 if i == 11 else 0.5)
		var unit_sum := 0.0
		for count: int in weights:
			unit_sum += absf(count)
		var unit := (u1 - u0) / unit_sum
		var centers := kit_rhythm(u0, u1, weights)
		kit_night("flats_warm", 17.0)
		kit_flat(5.6)
		var bay := 0
		for count: int in weights:
			if count < 0:
				continue
			var u := centers[bay]
			bay += 1
			var half := minf(count * unit * 0.33, 1.6)
			if i in [7, 10, 11] and count == 2:
				for y: float in rows:
					if i == 10 and bay in [1, 7]:
						kit_loggia(u, y - 0.32, 2.62, half, Rail.GLASS, PAUZA_GLASS, PAUZA_WALL, PAUZA_GLASS)
					else:
						kit_casement(u, y - 0.26, 2.51, half, PAUZA_FRAME, PAUZA_GLASS, Bars.MULLION, false)
						kit_balcony_run(u - half - 0.18, u + half + 0.18, y - 0.28,
								Rail.GLASS, PAUZA_GLASS, PAUZA_WALL, 1.2, PAUZA_WALL)
			else:
				kit_casements([u], rows, 2.21, half, PAUZA_FRAME, PAUZA_GLASS,
						Bars.MULLION if count == 2 else Bars.NONE, true)
			if i in [0, 2] and count == 2:
				for y: float in rows:
					kit_lesenes(u + half - 0.01, u + half + 0.26, y - 0.18, y + 2.25, 1, PAUZA_ACCENT, 0.27)
		if stair:
			kit_night("glass_lantern", 17.0)
			kit_stair_strip(0.88 if i == 7 else width - 0.88, _g + 4.6, _g + 16.6,
					0.43, PAUZA_FRAME, Color("#968c7f"), 3.2)
		kit_shade(0.28, width - 0.28, _g + 16.94, 0.14, PAUZA_WALL)

	for i: int in [0, 2, 3, 4, 5, 6, 7, 10, 12]:
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		var street := i in [0, 2]
		var centers: Array = kit_rhythm(0.50, width - 0.50, rhythms[0 if i == 0 else 2]) if street \
				else _spread(0.50, width - 0.50, maxi(1, roundi(width / 4.4)))
		kit_night("flats_warm", 20.3)
		kit_flat(5.6)
		kit_casements(centers, [_g + 17.52], 1.94, 0.75, PAUZA_FRAME, PAUZA_GLASS, Bars.NONE, false)


## Two pairs of shopfronts flank the timber-lined portico.
func _pauza_entry(base: PackedVector2Array) -> void:
	for i: int in [0, 4]:
		var a := base[i]
		var b := base[(i + 1) % base.size()]
		var width := kit_front_out(a, b, _out(base, a, b))
		kit_night("retail_podium", 4.2)
		for u: float in kit_rhythm(0.45, width - 0.45, [1.2, 1.0]):
			kit_shopfront(u, _g + 0.17, _g + 3.27, width * 0.20, PAUZA_FRAME, PAUZA_GLASS, PAUZA_ACCENT)
	var width := kit_front_out(base[2], base[3], _out(base, base[2], base[3]))
	kit_lobby(0.26, width - 0.26, 3.50, PAUZA_LOBBY)
	kit_lesenes(0.18, width - 0.18, _g + 3.55, _g + 4.14, 1, PAUZA_ACCENT, width - 0.36)
	kit_face(0.13)
	kit_lesenes(0.29, width - 0.29, _g + 0.12, _g + 3.50, 5, PAUZA_FRAME, 0.10)


# --- Słupecka 6 (docs/landmarks/specs/polityka_bldg.md) ----------------------------------------

const SLUPECKA_EDITORIAL_WALL := Color("#d3d1c7")
const SLUPECKA_EDITORIAL_BASE := Color("#44484a")
const SLUPECKA_EDITORIAL_ROOF := Color("#676970")
const SLUPECKA_EDITORIAL_CANOPY := Color("#96999a")
const SLUPECKA_EDITORIAL_FRAME := Color("#57716d")
const SLUPECKA_EDITORIAL_GLASS := Color("#71848d")


## Two ranges around a narrow link, with a rooftop room above the Słupecka corner.
func _build_polityka_bldg(site: Dictionary) -> void:
	var origin := Vector2(-2857.6, 1502.9)
	kit_front(origin, origin + Vector2(0.23, -0.973))
	_g = _ground_under(site["zone"][0])
	_mode = M_STONE
	var body := _lpoly([[0.0, 0.0], [14.4, -0.95], [14.6, 3.0], [21.1, 2.7], [24.2, 4.5],
		[24.1, -1.2], [38.3, -1.1], [38.2, 3.0], [49.2, 3.0], [49.2, 22.6], [41.9, 21.9],
		[37.6, 22.5], [19.8, 22.4], [19.3, 19.5], [15.5, 17.4], [15.7, 19.6], [1.3, 19.6]])
	var south := _lpoly([[0.0, 0.0], [14.4, -0.95], [14.6, 3.0], [17.2, 2.9], [17.2, 18.4],
		[15.5, 17.4], [15.7, 19.6], [1.3, 19.6]])
	var north := _lpoly([[24.1, -1.2], [38.3, -1.1], [38.2, 3.0], [49.2, 3.0], [49.2, 22.6],
		[41.9, 21.9], [37.6, 22.5], [24.1, 22.4]])
	var upper := _lrect(Rect2(3.8, 3.4, 10.0, 12.5))
	var canopy := _lrect(Rect2(2.65, 2.35, 12.15, 15.0))
	_prism(body, _g - 0.9, _g + 3.7, SLUPECKA_EDITORIAL_BASE, Color.TRANSPARENT)
	for i in body.size():
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var link := i in [3, 4, 12, 13]
		var wall := SLUPECKA_EDITORIAL_WALL.darkened(0.38) if link else SLUPECKA_EDITORIAL_WALL
		_wall(a, b, _g + 3.7, _g + 16.7, _out(body, a, b), wall)
	_cap(body, _g + 16.7, SLUPECKA_EDITORIAL_ROOF.darkened(0.15))
	_prism(north, _g + 16.7, _g + 17.6, SLUPECKA_EDITORIAL_WALL, SLUPECKA_EDITORIAL_ROOF)
	_prism(south, _g + 16.7, _g + 18.5, SLUPECKA_EDITORIAL_WALL, SLUPECKA_EDITORIAL_ROOF.lightened(0.12))
	_prism(upper, _g + 18.5, _g + 21.7, SLUPECKA_EDITORIAL_WALL, Color.TRANSPARENT)
	_prism(canopy, _g + 21.7, _g + 22.1, SLUPECKA_EDITORIAL_CANOPY, SLUPECKA_EDITORIAL_CANOPY)
	_soffit(canopy, _g + 21.7, SLUPECKA_EDITORIAL_CANOPY.darkened(0.22))
	_collide(body)
	_slupecka_office_faces(body, upper)
	_slupecka_entry(body)


## The corner extension has dressed punched bays while the older range has compact openings.
func _slupecka_office_faces(body: PackedVector2Array, upper: PackedVector2Array) -> void:
	var rhythms := {0: [1, 1, 1.2, 1, 1], 2: [1, 1, 1], 5: [1, 1, 1, 1, 1],
		7: [1, 1, 1, 1], 9: [1, 1], 10: [1, 1], 11: [-0.6, 1.3, 1.3, 1, 1, 1],
		15: [1, 1, 1, 1, 1], 16: [1, 1, 1.2, 1.2, 1, 1]}
	var rows := [_g + 4.96, _g + 8.41, _g + 11.86, _g + 15.31]
	for i: int in rhythms:
		var a := body[i]
		var b := body[(i + 1) % body.size()]
		var width := kit_front_out(a, b, _out(body, a, b))
		var centers := kit_rhythm(0.48, width - 0.48, rhythms[i])
		var front := i >= 9
		kit_night("office_rows", 18.5)
		if front:
			kit_casements(centers, rows, 1.34, 0.69 if width > 7.0 else 0.54,
					SLUPECKA_EDITORIAL_FRAME, SLUPECKA_EDITORIAL_GLASS, Bars.MULLION, false)
		else:
			kit_panes(centers, rows, 0.98, 1.28, SLUPECKA_EDITORIAL_GLASS, 0.07)
		if i in [15, 16]:
			kit_shade(0.18, width - 0.18, _g + 18.38, 0.22, SLUPECKA_EDITORIAL_WALL)

	for i: int in [0, 1, 2, 3]:
		var a := upper[i]
		var b := upper[(i + 1) % upper.size()]
		var width := kit_front_out(a, b, _out(upper, a, b))
		kit_night("office_rows", 21.7)
		kit_casements(kit_rhythm(0.4, width - 0.4, [1, 1.25, 1]), [_g + 19.06], 1.72,
				0.94, SLUPECKA_EDITORIAL_FRAME, SLUPECKA_EDITORIAL_GLASS, Bars.NONE, false)

	var link_width := kit_front_out(body[3], body[4], _out(body, body[3], body[4]))
	kit_night("office_rows", 16.7)
	for y: float in rows:
		kit_ribbon(0.28, link_width - 0.28, y - 0.52, 1.93, 1.35,
				SLUPECKA_EDITORIAL_FRAME, SLUPECKA_EDITORIAL_GLASS)
	link_width = kit_front_out(body[13], body[14], _out(body, body[13], body[14]))
	kit_night("glass_lantern", 16.7)
	kit_stair_strip(link_width * 0.5, _g + 4.01, _g + 16.3, 0.48,
			SLUPECKA_EDITORIAL_FRAME, Color("#788a93"), 3.1)


## The small fictional red masthead is built into the building surface, above the corner lobby.
func _slupecka_entry(body: PackedVector2Array) -> void:
	var width := kit_front_out(body[15], body[16], _out(body, body[15], body[16]))
	kit_night("office_rows", 3.7)
	kit_shopfront(width * 0.34, _g + 0.23, _g + 2.61, 3.50,
			SLUPECKA_EDITORIAL_FRAME, SLUPECKA_EDITORIAL_GLASS, SLUPECKA_EDITORIAL_BASE)
	width = kit_front_out(body[16], body[0], _out(body, body[16], body[0]))
	kit_night("office_rows", 3.7)
	kit_shopfront(width * 0.24, _g + 0.23, _g + 2.61, 3.2,
			SLUPECKA_EDITORIAL_FRAME, SLUPECKA_EDITORIAL_GLASS, SLUPECKA_EDITORIAL_BASE)
	var mid := width * 0.69
	kit_lobby(mid - 2.55, mid + 2.55, 2.85, Color("#948579"))
	kit_face(0.14)
	kit_lesenes(mid - 2.54, mid + 2.54, _g + 0.1, _g + 2.85, 5, SLUPECKA_EDITORIAL_FRAME, 0.10)
	kit_face(0.0)
	const WORD := "REDAKCJA"
	const PITCH := 0.091
	var left := mid - PixelFont.width(WORD) * PITCH * 0.5
	PixelFont.each_pixel(WORD, 0, func(x: int, row: int) -> void:
		var u := left + x * PITCH
		var y := _g + 3.01 + (PixelFont.BODY + 6 - row) * PITCH
		_kquad(u, u + PITCH, y, y + PITCH, 0.17, Color("#c94448"), M_LAMP))


# --- Strzelnica Legia (docs/landmarks/specs/strzelnica_legia.md) -------------------------------

const STRZELNICA_WALL := Color("#c5af77")
const STRZELNICA_ACCENT := Color("#6d7161")
const STRZELNICA_FRAME := Color("#3c4143")
const STRZELNICA_ROOF := Color("#545a60")
const STRZELNICA_EAVE := 4.3


## The long hall has one continuous shallow roof. The separate section office stays in the map.
func _build_strzelnica_legia(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var width := kit_front(outline[0], outline[2])
	var depth := 13.9
	var hall := _lrect(Rect2(0.0, 0.0, width, depth))
	var eave := _g + STRZELNICA_EAVE
	_prism(hall, _g - 0.7, eave, STRZELNICA_WALL, Color.TRANSPARENT)
	_gable(width, 0.0, depth * 0.5, depth * 0.5, eave, 0.7, STRZELNICA_WALL, STRZELNICA_ROOF)
	kit_chimney(width * 0.53, 4.6, eave + 0.41, 0.47, STRZELNICA_FRAME, 1.0)
	_strzelnica_fronts(hall)
	_collide(outline)


## The Czerniakowska end has the one sign and door. The parking wall is largely blind.
func _strzelnica_fronts(hall: PackedVector2Array) -> void:
	var width := kit_front_out(hall[1], hall[2], _out(hall, hall[1], hall[2]))
	var door := kit_rhythm(0.45, width - 0.45, [-1, 1.2, -2.8])[0]
	kit_night("public_dark")
	kit_shade(0.06, width - 0.06, _g + STRZELNICA_EAVE - 0.06, 0.24, STRZELNICA_WALL)
	kit_shade(0.06, width - 0.06, _g + 0.31, 0.31, STRZELNICA_WALL)
	kit_face(0.035)
	kit_gateway(door, _g + 0.04, 2.27, 0.88, STRZELNICA_FRAME, false)
	kit_face(0.0)
	kit_lobby(door - 0.65, door + 0.65, 2.21, Color("#c4a478"), true)
	kit_canopy(door, _g + 2.64, 1.52, 0.62, STRZELNICA_ACCENT, STRZELNICA_WALL)
	kit_lesenes(door - 3.32, door + 3.32, _g + 2.95, _g + 3.82, 1, STRZELNICA_ACCENT, 6.64)
	kit_face(0.04)
	kit_letters("KLUB LEGUMINY", door, _g + 3.07, 0.62, Color("#e2dcc6"))
	kit_face(0.13)
	kit_lesenes(door, door, _g + 0.10, _g + 2.21, 1, STRZELNICA_FRAME, 0.13)
	width = kit_front_out(hall[0], hall[1], _out(hall, hall[0], hall[1]))
	kit_shade(0.08, width - 0.08, _g + STRZELNICA_EAVE - 0.05, 0.18, STRZELNICA_WALL)


# --- Development ministry (docs/landmarks/specs/ministerstwo_rozwoju.md) ------------------------

const MIN_ROZ_WALL := Color("#b9b3a6")
const MIN_ROZ_BASE := Color("#807970")
const MIN_ROZ_ROOF := Color("#555c62")
const MIN_ROZ_CORNICE := 15.8
const MIN_ROZ_DECK := 19.6


## The two courtyard voids run through the perimeter, with the low hall in the smaller court.
func _build_ministerstwo_rozwoju(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var origin := Vector2(-181.9, 556.2)
	kit_front(origin, origin + Vector2(0.283, 0.959))
	var body := _lpoly([
		[0.0, -20.0], [114.75, -20.6], [115.1, 37.5], [0.15, 38.0],
		[-0.85, 23.0], [0.1, 18.0], [4.08, 17.9], [4.05, 0.0], [0.0, 0.0],
	])
	var base := _lpoly([
		[0.0, -17.6], [112.5, -18.2], [112.85, 37.5], [0.15, 38.0],
		[-0.85, 23.0], [0.1, 18.0], [4.08, 17.9], [4.05, 0.0], [0.0, 0.0],
	])
	var attic := _lpoly([
		[1.25, -18.7], [113.4, -19.35], [113.7, 36.2], [1.55, 36.55],
		[0.56, 23.3], [1.36, 19.3], [5.38, 19.15], [5.35, -1.3], [1.27, -1.3],
	])
	var north_court := _lrect(Rect2(12.2, -4.8, 52.1, 27.2))
	var south_court := _lrect(Rect2(76.7, -4.9, 26.1, 27.2))
	_cap(north_court, _g + 0.05, Color("#8a584d"))
	_cap(south_court, _g + 0.05, Color("#777473"))
	_holes = [north_court, south_court]
	_prism(base, _g - 0.8, _g + 4.4, MIN_ROZ_BASE, Color.TRANSPARENT)
	_prism(body, _g + 4.4, _g + MIN_ROZ_CORNICE, MIN_ROZ_WALL, MIN_ROZ_ROOF)
	_prism(attic, _g + MIN_ROZ_CORNICE, _g + MIN_ROZ_DECK, MIN_ROZ_WALL.darkened(0.06), MIN_ROZ_ROOF)
	_soffit(_lpoly([[0.0, -20.0], [114.75, -20.6], [114.77, -18.2],
			[112.5, -18.2], [0.0, -17.6]]),
			_g + 4.4, MIN_ROZ_BASE)
	_soffit(_lpoly([[112.5, -18.2], [114.77, -18.2], [115.1, 37.5], [112.85, 37.5]]),
			_g + 4.4, MIN_ROZ_BASE)
	_collide(base)
	for court: PackedVector2Array in _holes:
		for i in court.size():
			var a := court[i]
			var b := court[(i + 1) % court.size()]
			_wall(a, b, _g - 0.8, _g + MIN_ROZ_DECK, -_out(court, a, b), MIN_ROZ_WALL)
		_collide(court)
	_holes.clear()

	var hall := _w(90.2, 8.0)
	var drum := _circle(hall, 10.45, 24)
	var shoulder := _circle(hall, 8.62, 24)
	var crown := _circle(hall, 5.15, 24)
	var dome := Color("#566b7c")
	_prism(drum, _g + 0.04, _g + 4.5, MIN_ROZ_BASE, Color.TRANSPARENT)
	_frustum(drum, _g + 4.5, shoulder, _g + 7.5, dome)
	_frustum(shoulder, _g + 7.5, crown, _g + 8.95, dome)
	_pyramid(crown, _g + 8.95, _g + 9.4, dome)
	_collide(drum)

	for housing: Rect2 in [
		Rect2(5.5, -9.8, 3.4, 2.15), Rect2(8.1, 27.6, 3.5, 2.35),
		Rect2(68.4, -0.2, 2.75, 2.5), Rect2(68.4, 6.2, 3.1, 3.75),
		Rect2(68.4, 12.2, 2.75, 2.15),
	]:
		_lbox(housing.position.x, housing.position.y, housing.size.x, housing.size.y,
				_g + MIN_ROZ_DECK, _g + 22.1, MIN_ROZ_WALL.darkened(0.30), M_STONE, MIN_ROZ_ROOF.lightened(0.14))
	for bank: Rect2 in [
		Rect2(33.0, -12.9, 23.0, 0.55), Rect2(89.0, -12.9, 22.0, 0.55),
		Rect2(34.0, 29.5, 23.0, 0.55), Rect2(89.0, 29.5, 20.0, 0.55),
	]:
		_lbox(bank.position.x, bank.position.y, bank.size.x, bank.size.y,
				_g + MIN_ROZ_DECK, _g + 20.16, MIN_ROZ_ROOF.lightened(0.36))
	_min_roz_elevations(body, base, attic, [north_court, south_court])


const MIN_ROZ_FRAME := Color("#4c504e")
const MIN_ROZ_GLASS := Color("#6e777c")
const MIN_ROZ_SQUARE := [
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.25,
	1.25, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
]
const MIN_ROZ_SOUTH := [1, 1, 1, 1, 1, 1.15, 1.15, 1.15, 1.15, 1, 1, 1, 1, 1]


## The two gallery faces share the same floor levels, with a separate recessed back wall.
func _min_roz_elevations(body: PackedVector2Array, base: PackedVector2Array,
		attic: PackedVector2Array, courts: Array) -> void:
	var floors := [_g + 5.55, _g + 8.92, _g + 12.25]
	var stone := MIN_ROZ_WALL.darkened(0.16)
	for edge in [0, 1]:
		var rhythm := MIN_ROZ_SQUARE if edge == 0 else MIN_ROZ_SOUTH
		var out := _out(body, body[edge], body[edge + 1])
		var width := kit_front_out(body[edge], body[edge + 1], out)
		kit_night("public_dark")
		var bays := kit_rhythm(1.3, width - 1.3, rhythm)
		for floor_y: float in floors:
			kit_casements(bays, [floor_y], 1.8, 0.85, MIN_ROZ_FRAME, MIN_ROZ_GLASS,
					Bars.MULLION if edge == 0 and floor_y < floors[2] else Bars.NONE,
					false, stone if edge == 0 else Color.TRANSPARENT)
		kit_face(0.03)
		for y: float in [_g + 7.91, _g + 11.25, _g + 15.65]:
			kit_shade(0.45, width - 0.45, y, 0.15, MIN_ROZ_WALL)
		kit_face(0.0)
		if edge == 0:
			kit_flood(FLOOD_WARM)
			for i in range(2, bays.size() - 2, 4):
				var pier := (bays[i] + bays[i + 1]) * 0.5
				kit_lesenes(pier, pier, _g + 4.52, _g + 15.5, 1, MIN_ROZ_WALL, 0.56)
			_flood = false

		# Long square columns stand under the overhang. The glazing sits behind them.
		var openings := 29 if edge == 0 else 12
		kit_face(-0.17)
		for i in openings + 1:
			var pier := lerpf(1.35, width - 1.35, float(i) / float(openings))
			if edge == 0 and i % 4 == 2:
				kit_flood(FLOOD_WARM)
			kit_ledge(pier - 0.28, pier + 0.28, _g + 0.56, 3.8, stone, 0.47)
			_flood = false
		kit_ledge(0.2, width - 0.5, _g + 0.04, 0.54, MIN_ROZ_BASE, 0.32)
		if edge == 0:
			kit_ledge(width * 0.5 - 5.4, width * 0.5 + 5.4, _g + 0.04, 0.24, stone, 1.16)
			kit_ledge(width * 0.5 - 5.15, width * 0.5 + 5.15, _g + 0.29, 0.22, stone, 0.75)
		width = kit_front_out(base[edge], base[edge + 1], out)
		kit_night("public_dark")
		kit_shade(0.4, width - 0.6, _g + 4.29, 3.59, MIN_ROZ_BASE.darkened(0.24))
		for u: float in _spread(1.5, width - 1.5, openings):
			if edge == 0 and absf(u - width * 0.5) < 3.8:
				continue
			kit_panes([u], [_g + 0.9], 2.05, 2.42, MIN_ROZ_GLASS.darkened(0.23), 0.08, false)
		if edge == 0:
			for offset: float in [-1.92, 0.0, 1.92]:
				var door := width * 0.5 + offset
				kit_lobby(door - 0.86, door + 0.86, 3.35, Color("#b29a78"), true)
		width = kit_front_out(attic[edge], attic[edge + 1], _out(attic, attic[edge], attic[edge + 1]))
		kit_night("public_dark")
		kit_casements(kit_rhythm(1.25, width - 1.25, rhythm), [_g + 16.62],
				1.4, 0.72, MIN_ROZ_FRAME, MIN_ROZ_GLASS, Bars.NONE, false)

	# The west range and the two courts use the quieter punched-window pattern.
	var width := kit_front_out(body[2], body[3], _out(body, body[2], body[3]))
	kit_night("public_dark")
	kit_panes(_spread(1.25, width - 1.25, 29), [_g + 1.5, _g + 5.55, _g + 8.92, _g + 12.25],
			1.66, 1.74, MIN_ROZ_GLASS.darkened(0.14))
	width = kit_front_out(attic[2], attic[3], _out(attic, attic[2], attic[3]))
	kit_night("public_dark")
	kit_panes(_spread(1.25, width - 1.25, 29), [_g + 16.62], 1.45, 1.36, MIN_ROZ_GLASS)
	for end: Array in [[3, [-1.1, 1, 1, -0.75]], [6, [1, 1, 1, 1, 1]], [8, [-0.75, 1, 1, -1.1]]]:
		var edge: int = end[0]
		var next := (edge + 1) % body.size()
		width = kit_front_out(body[edge], body[next], _out(body, body[edge], body[next]))
		kit_night("public_dark")
		kit_casements(kit_rhythm(0.35, width - 0.35, end[1]), floors, 1.7, 0.69,
				MIN_ROZ_FRAME, MIN_ROZ_GLASS, Bars.MULLION, false)
		width = kit_front_out(attic[edge], attic[next], _out(attic, attic[edge], attic[next]))
		kit_night("public_dark")
		kit_panes(kit_rhythm(0.35, width - 0.35, end[1]), [_g + 16.62], 1.26, 1.32, MIN_ROZ_GLASS)
	for court: PackedVector2Array in courts:
		for i in court.size():
			var a := court[i]
			var b := court[(i + 1) % court.size()]
			width = kit_front_out(a, b, -_out(court, a, b))
			kit_night("public_dark")
			kit_panes(_spread(1.2, width - 1.2, roundi(width / 3.7)),
					[_g + 5.55, _g + 8.92, _g + 12.25, _g + 16.62],
					1.54, 1.62, MIN_ROZ_GLASS)


func _find_approach_monuments() -> void:
	for key: String in APPROACH_MONUMENTS:
		var model: Array = APPROACH_MONUMENTS[key]
		kit_front(model[0], model[0] + model[1])
		var extent: Vector2 = model[2]
		_add_site(key, [_rect(0.0, 0.0, extent.x, extent.y)])


## The sculpture, its inscriptions and documented fixtures in the shared landmark mesh.
const APPROACH_INSCRIPTION := Color("#625b50")
const APPROACH_LAMP := Color("#ffe4bc")
func _build_approach_monument(site: Dictionary) -> void:
	var model: Array = APPROACH_MONUMENTS[site["key"]]
	kit_front(model[0], model[0] + model[1])
	_g = map.terrain_height(_o.x, _o.y)
	_mode = M_STONE
	kit_night("public_dark")
	match site["key"]:
		"pomnik_reagana":
			_build_pomnik_reagana()
		"pomnik_dmowskiego":
			_build_pomnik_dmowskiego()
		"pomnik_roweckiego":
			_build_pomnik_roweckiego()
		"pomnik_paderewskiego":
			_build_pomnik_paderewskiego()
		"pomnik_korfantego":
			_build_pomnik_korfantego()
		"pomnik_daszynskiego":
			_build_pomnik_daszynskiego()


## A sculpture section in the local frame: forward offset, height, half depth, half width.
func _approach_cast_ring(section: Vector4) -> PackedVector2Array:
	var u := section.x
	var depth := section.z
	var width := section.w
	return _lpoly([[u - depth, -width * 0.68], [u - depth * 0.65, -width],
		[u + depth * 0.65, -width], [u + depth, -width * 0.68],
		[u + depth, width * 0.68], [u + depth * 0.65, width],
		[u - depth * 0.65, width], [u - depth, width * 0.68]])


## Join the measured silhouettes into a single faceted casting without caps at the joints.
func _approach_cast(y: float, sections: Array[Vector4], bronze: Color) -> void:
	var ring := _approach_cast_ring(sections[0])
	for i in range(1, sections.size()):
		var next := _approach_cast_ring(sections[i])
		_frustum(ring, y + sections[i - 1].y, next, y + sections[i].y, bronze)
		ring = next
	_cap(ring, y + sections[-1].y, bronze.lightened(0.07))


## Convert sculpted shoulder, elbow and hand points to a bent sleeve.
func _approach_arm(shoulder: Vector3, elbow: Vector3, hand: Vector3, width: float, bronze: Color) -> void:
	var joints: Array[Vector3] = []
	for point: Vector3 in [shoulder, elbow, hand]:
		var plan := _w(point.x, point.z)
		joints.append(Vector3(plan.x, _g + point.y, plan.y))
	_beam(joints[0], joints[1], width, bronze)
	_beam(joints[1], joints[2], width * 0.82, bronze)
	_lbox(hand.x, hand.z, width * 0.43, width * 0.42,
			_g + hand.y - width * 0.38, _g + hand.y + width * 0.38, bronze.lightened(0.06))


## Engraving bands on a sculpture's outward face. Widths are the relative line lengths.
func _approach_inscription(front: float, side: float, y: float, half: float,
		widths: PackedFloat32Array, ink: Color) -> void:
	var axis := _a
	var face := _w(front, side)
	kit_front_out(face - _b, face + _b, axis)
	for i in widths.size():
		var w := half * widths[i]
		var bottom := _g + y - float(i) * 0.082
		_kquad(1.0 - w, 1.0 + w, bottom, bottom + 0.027, 0.0, ink)


## A small fixture lens in the horizontal plane, merged into the stone mesh.
func _approach_lens(u: float, v: float, y: float, hu: float, hv: float) -> void:
	var ring := _rect(u, v, hu, hv)
	_mode = M_LAMP
	_quad(Vector3(ring[0].x, y, ring[0].y), Vector3(ring[1].x, y, ring[1].y),
			Vector3(ring[2].x, y, ring[2].y), Vector3(ring[3].x, y, ring[3].y),
			Vector3.UP, APPROACH_LAMP)
	_mode = M_STONE


func _build_pomnik_reagana() -> void:
	var granite := Color("#8d6058")
	var bronze := Color("#4b4940")
	_lbox(0.0, 0.0, 1.30, 1.35, _g - 0.18, _g + 0.12, Color("#a79b91"))
	_lbox(0.0, 0.0, 0.91, 1.13, _g + 0.12, _g + 0.81, granite)
	_frustum(_rect(0.18, 0.0, 0.56, 0.83), _g + 0.81,
			_rect(0.19, 0.0, 0.51, 0.75), _g + 2.43, granite)
	_lbox(0.21, 0.0, 0.53, 0.78, _g + 2.43, _g + 2.55, granite.lightened(0.09))
	_approach_cast(_g, [Vector4(-0.38, 1.94, 0.27, 0.37), Vector4(-0.38, 2.47, 0.29, 0.49),
		Vector4(-0.32, 2.86, 0.29, 0.48), Vector4(-0.28, 3.02, 0.13, 0.20),
		Vector4(-0.23, 3.07, 0.14, 0.13), Vector4(-0.21, 3.30, 0.17, 0.14),
		Vector4(-0.24, 3.50, 0.09, 0.09)], bronze)
	_approach_arm(Vector3(-0.32, 2.84, -0.38), Vector3(-0.28, 2.54, -0.60),
			Vector3(0.29, 2.61, -0.47), 0.20, bronze)
	_approach_arm(Vector3(-0.32, 2.84, 0.38), Vector3(-0.24, 2.49, 0.59),
			Vector3(0.28, 2.61, 0.48), 0.20, bronze)
	_collide_span(_rect(0.0, 0.0, 0.96, 1.13), _g - 0.18, _g + 2.55)
	# The small circular seal and its lighter centre, on the front of the lectern.
	var seal := _w(0.748, 0.0)
	var centre := Vector3(seal.x, _g + 1.91, seal.y)
	var normal := Vector3(_a.x, 0.0, _a.y)
	var span := Vector3(_b.x, 0.0, _b.y)
	for i in 10:
		var a := TAU * i / 10.0
		var b := TAU * (i + 1) / 10.0
		_tri(centre, centre + 0.225 * (cos(a) * span + sin(a) * Vector3.UP),
				centre + 0.225 * (cos(b) * span + sin(b) * Vector3.UP),
				normal, Color("#4a4034"), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)
	_kquad_on_reagan_seal()
	_approach_inscription(0.938, 0.0, 0.60, 0.60, [1.0, 0.73], Color("#c4aa8a"))


## The seal's gold relief reads as a small pair of wings on the dark circular field.
func _kquad_on_reagan_seal() -> void:
	var axis := _a
	var foot := _o
	var side := _b
	var front := _w(0.782, 0.0)
	kit_front_out(front - side, front + side, axis)
	_kquad(0.865, 1.135, _g + 1.90, _g + 1.945, 0.0, Color("#b29157"))
	_kquad(0.963, 1.037, _g + 1.83, _g + 2.00, 0.0, Color("#b29157"))
	kit_front(foot, foot + axis)


func _build_pomnik_dmowskiego() -> void:
	var granite := Color("#a18c83")
	var bronze := Color("#55554a")
	_lbox(0.0, 0.0, 1.75, 1.75, _g - 0.20, _g + 0.16, granite)
	kit_flood(FLOOD_CREAM)
	_approach_cast(_g + 0.16, [Vector4(-0.07, 0.0, 0.67, 0.73),
		Vector4(-0.05, 0.78, 0.61, 0.65), Vector4(-0.10, 1.95, 0.53, 0.86),
		Vector4(0.02, 2.80, 0.40, 0.50), Vector4(0.01, 4.03, 0.34, 0.61),
		Vector4(0.08, 4.25, 0.17, 0.26), Vector4(0.16, 4.44, 0.18, 0.17),
		Vector4(0.17, 4.75, 0.20, 0.18), Vector4(0.13, 5.00, 0.12, 0.12)], bronze)
	_approach_arm(Vector3(0.03, 4.12, -0.50), Vector3(0.13, 3.35, -0.62),
			Vector3(0.47, 3.15, -0.51), 0.28, bronze)
	_approach_arm(Vector3(0.03, 4.10, 0.51), Vector3(0.04, 3.15, 0.70),
			Vector3(0.23, 2.54, 0.76), 0.27, bronze.darkened(0.08))
	_lbox(0.49, -0.52, 0.20, 0.07, _g + 2.98, _g + 3.37, bronze.lightened(0.08))
	_prism(_circle(_w(0.20, 0.78), 0.25, 6), _g + 2.34, _g + 2.48, bronze, bronze)
	_collide_span(_rect(0.0, 0.0, 0.70, 0.75), _g - 0.15, _g + 2.0)
	_flood = false
	var light := _w(2.18, 0.0)
	var grade: float = map.ground_height(light.x, light.y)
	_approach_lens(2.18, 0.0, grade + 0.046, 0.15, 0.23)
	_approach_inscription(0.617, 0.0, 0.69, 0.32, [1.0, 0.85, 0.93, 0.66], Color("#8d8875"))


func _build_pomnik_roweckiego() -> void:
	var granite := Color("#9b9996")
	_lbox(0.0, 0.0, 1.12, 1.16, _g - 0.18, _g + 0.11, granite.darkened(0.09))
	_frustum(_rect(0.0, 0.0, 0.90, 1.0), _g + 0.11,
			_rect(-0.06, 0.0, 0.87, 0.95), _g + 3.18, granite)
	_frustum(_rect(-0.06, 0.0, 0.87, 0.95), _g + 3.18,
			_rect(-0.17, 0.0, 0.60, 0.80), _g + 4.85, granite)
	_frustum(_rect(-0.17, 0.0, 0.60, 0.80), _g + 4.85,
			_rect(0.05, 0.0, 0.46, 0.69), _g + 5.32, granite.lightened(0.04))
	_frustum(_rect(0.05, 0.0, 0.46, 0.69), _g + 5.32,
			_rect(0.09, 0.0, 0.24, 0.29), _g + 5.56, granite)
	_frustum(_rect(0.09, 0.0, 0.24, 0.29), _g + 5.56,
			_rect(0.15, 0.0, 0.30, 0.27), _g + 6.05, granite.darkened(0.08))
	_lbox(0.15, 0.0, 0.38, 0.36, _g + 6.05, _g + 6.25, granite)
	_collide_span(_rect(0.0, 0.0, 0.90, 1.0), _g - 0.15, _g + 3.18)
	_approach_inscription(0.916, 0.0, 1.75, 0.42, [0.85, 1.0, 0.9, 0.58], APPROACH_INSCRIPTION)
	# The anchor as a dark, two-part relief above the inscription.
	var anchor := Color("#54544e")
	kit_letters("P", 1.0, _g + 2.38, 0.37, anchor)
	kit_letters("W", 1.0, _g + 2.06, 0.37, anchor)


func _build_pomnik_paderewskiego() -> void:
	var granite := Color("#b7ad98")
	var bronze := Color("#46534e")
	_lbox(0.16, 0.0, 1.60, 1.75, _g - 0.17, _g + 0.10, Color("#525452"))
	_lbox(0.0, 0.0, 0.825, 1.125, _g + 0.10, _g + 0.85, granite)
	_lbox(-0.25, 0.0, 0.47, 0.57, _g + 0.85, _g + 1.80, bronze.darkened(0.16))
	_frustum(_rect(-0.60, 0.0, 0.20, 0.60), _g + 1.37,
			_rect(-0.61, 0.0, 0.17, 0.57), _g + 2.60, bronze, bronze)
	_approach_cast(_g, [Vector4(-0.15, 1.59, 0.37, 0.47), Vector4(-0.15, 2.44, 0.31, 0.47),
		Vector4(-0.07, 2.70, 0.17, 0.26), Vector4(-0.01, 2.78, 0.14, 0.13),
		Vector4(-0.02, 3.10, 0.17, 0.15), Vector4(-0.04, 3.25, 0.10, 0.09)], bronze)
	for side: float in [-1.0, 1.0]:
		_lbox(0.25, side * 0.27, 0.45, 0.16, _g + 1.51, _g + 1.89, bronze)
		_frustum(_rect(0.66, side * 0.28, 0.19, 0.16), _g + 0.85,
				_rect(0.56, side * 0.27, 0.22, 0.19), _g + 1.65, bronze.darkened(0.06))
		_approach_arm(Vector3(-0.16, 2.52, side * 0.38), Vector3(-0.02, 2.05, side * 0.53),
				Vector3(0.44, 2.02, side * 0.31), 0.23, bronze)
	_collide_span(_rect(0.0, 0.0, 0.825, 1.125), _g - 0.12, _g + 0.85)
	_approach_inscription(0.852, 0.0, 0.45, 0.84, [0.68, 1.0, 0.42], APPROACH_INSCRIPTION)


func _build_pomnik_korfantego() -> void:
	var granite := Color("#a5a19a")
	var dark := Color("#343536")
	var bronze := Color("#514e40")
	_lbox(0.0, 0.0, 4.20, 4.20, _g - 0.30, _g + 0.10, granite.darkened(0.06))
	_lbox(-0.12, 0.0, 2.70, 2.70, _g + 0.10, _g + 0.26, granite)
	_lbox(-0.18, 0.0, 1.50, 1.50, _g + 0.26, _g + 0.42, granite.lightened(0.05))
	_lbox(-4.45, 0.0, 0.15, 6.0, _g - 0.24, _g + 0.45, granite.darkened(0.11))
	kit_flood(FLOOD_CREAM)
	_lbox(-0.19, 0.51, 0.55, 0.62, _g + 0.42, _g + 1.92, dark)
	_collide_span(_rect(-0.15, 0.0, 1.00, 1.38), _g - 0.15, _g + 1.92)
	var terrace := _o
	_o = _w(-0.17, -0.75)
	_approach_cast(_g, [Vector4(-0.05, 1.24, 0.21, 0.28), Vector4(-0.03, 1.86, 0.23, 0.32),
		Vector4(0.02, 2.39, 0.20, 0.37), Vector4(0.04, 2.56, 0.10, 0.17),
		Vector4(0.07, 2.63, 0.11, 0.12), Vector4(0.08, 2.81, 0.13, 0.12),
		Vector4(0.05, 2.92, 0.08, 0.08)], bronze)
	for side: float in [-1.0, 1.0]:
		_frustum(_rect(side * 0.09, side * 0.17, 0.16, 0.13), _g + 0.42,
				_rect(0.0, side * 0.13, 0.16, 0.15), _g + 1.43, bronze)
	_approach_arm(Vector3(0.0, 2.35, 0.30), Vector3(0.0, 2.03, 0.64),
			Vector3(0.17, 1.97, 0.82), 0.20, bronze)
	_approach_arm(Vector3(0.0, 2.36, -0.29), Vector3(0.02, 1.94, -0.40),
			Vector3(0.15, 1.75, -0.26), 0.19, bronze)
	_o = terrace
	_flood = false
	# Eight small lenses in the apron and seven close to the bronze and inscription block.
	for side: float in [-1.0, 1.0]:
		for along: float in [-3.0, -1.0, 1.0, 3.0]:
			_approach_lens(along, side * 3.53, _g + 0.132, 0.065, 0.065)
	for lateral: float in [-1.12, -0.58, 0.0, 0.58, 1.12]:
		_approach_lens(0.94, lateral, _g + 0.452, 0.075, 0.075)
	for lateral: float in [-0.96, 0.96]:
		_approach_lens(-1.32, lateral, _g + 0.452, 0.075, 0.075)
	var post := Color("#2c2b29")
	_lbox(-2.85, 3.63, 0.055, 0.055, _g + 0.10, _g + 4.10, post)
	_lbox(-2.85, 3.55, 0.08, 0.24, _g + 3.94, _g + 4.10, post)
	_mode = M_LAMP
	for lateral: float in [3.37, 3.55]:
		_lbox(-2.85, lateral, 0.075, 0.061, _g + 3.905, _g + 3.94, APPROACH_LAMP)
	_mode = M_STONE
	_approach_inscription(0.388, 0.51, 1.57, 0.46, [0.87, 1.0, 0.53, 0.87, 0.62], granite)


func _build_pomnik_daszynskiego() -> void:
	var granite := Color("#846359")
	var bronze := Color("#555049")
	_lbox(0.0, 0.0, 0.925, 1.075, _g - 0.22, _g + 0.30, granite)
	_frustum(_rect(0.31, 0.0, 0.50, 0.58), _g + 0.30,
			_rect(0.42, 0.0, 0.30, 0.44), _g + 2.73, bronze.darkened(0.10), bronze)
	_approach_cast(_g + 0.30, [Vector4(-0.30, 0.0, 0.47, 0.65),
		Vector4(-0.36, 1.45, 0.33, 0.60), Vector4(-0.25, 2.55, 0.33, 0.44),
		Vector4(-0.14, 3.58, 0.35, 0.63), Vector4(-0.08, 3.85, 0.17, 0.25),
		Vector4(-0.03, 3.97, 0.17, 0.15), Vector4(0.00, 4.29, 0.19, 0.16),
		Vector4(-0.04, 4.50, 0.11, 0.10)], bronze)
	_approach_arm(Vector3(-0.12, 3.80, -0.49), Vector3(0.19, 3.06, -0.59),
			Vector3(0.52, 3.14, -0.15), 0.28, bronze)
	_approach_arm(Vector3(-0.12, 3.79, 0.49), Vector3(0.19, 2.96, 0.60),
			Vector3(0.52, 2.80, 0.32), 0.26, bronze)
	_collide_span(_rect(0.0, 0.0, 0.925, 1.075), _g - 0.15, _g + 2.65)
	var plaque := _w(1.38, -1.03)
	var grade: float = map.ground_height(plaque.x, plaque.y)
	_lbox(1.38, -1.03, 0.04, 0.058, grade - 0.08, grade + 1.01, Color("#585957"))
	_lbox(1.44, -1.03, 0.027, 0.21, grade + 0.79, grade + 1.18, Color("#646563"))
	var foot := _g
	_g = grade
	_approach_inscription(1.497, -1.03, 1.086, 0.145, [1.0, 0.8, 0.68], Color("#aaa79b"))
	_g = foot
	# The face markings follow the taper of the lectern.
	var model: Array = APPROACH_MONUMENTS["pomnik_daszynskiego"]
	kit_front(model[0], model[0] + model[1])
	_approach_inscription(0.78, 0.0, 2.30, 0.34, [1.0, 0.79, 0.65], Color("#979082"))
