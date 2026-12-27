extends "res://scripts/landmarks/shared.gd"
## The two hipped ranges at the square, the apartments off Sewerynów and the block at Kopernika 11.
## The street row and the low court buildings have their own footprints and site owners.

const KP_SW := Vector2(-406.7, -488.6)
const KP_SE := Vector2(-337.4, -515.8)
const KP_NE := Vector2(-355.1, -560.6)
const KP_NW := Vector2(-367.4, -556.1)
const KP_COURT := Vector2(-353.7, -523.5)
const KP_BACK := Vector2(-414.1, -499.5)
const KP_EAVE := 13.65
const KP_RISE := 5.25
const KP_TALL_DECK := 28.5
const KP_BLOCK_DECK := 23.55
## The orange tile, silver dormers and warmer plaster are seen together in 3D view h000.
const KP_TILE := Color("#c36143")
const KP_ZINC := Color("#a4aeb6")
const KP_PLASTER := Color("#e1d2ab")
const KP_ARCADE := Color("#c6b9a2")
## Comparable light on these north and south surfaces still shows two different party materials.
const KP_TALL_NOTCH := [Vector2(-386.7, -592.3), Vector2(-393.9, -589.4), Vector2(-391.2, -582.6), Vector2(-383.9, -585.5)]
const KP_FIRE_BRICK := Color("#b88d79")
const KP_FIRE_PLASTER := Color("#c8c7c3")
const KP_BLOCK_METAL := Color("#b9bec1")
const KP_BLOCK_PLASTER := Color("#d3ccbe")
const KP_SHOP_AMBER := Color("#dba76c")
const KP_SHOP_CREAM := Color("#ded0ab")


## Find by a point inside each mapped wall so the sector index can supply the same outlines.
func _find_kp_obozna() -> void:
	for row: Array in [
		["kp_obozna", Vector2(-365.0, -509.0)],
		["kp_sewerynow_tall", Vector2(-400.0, -585.0)],
		["kopernika_block", Vector2(-340.0, -495.0)],
	]:
		var key: String = row[0]
		var ring := _outline_at(row[1])
		if ring.size() < 3:
			continue
		var zone: Array[PackedVector2Array] = [ring]
		if key == "kp_obozna":
			# The bounding-box centre of LoD2 run 2128 lies in the empty court of its L.
			var mid := Vector2(-375.4, -524.35)
			zone.append(PackedVector2Array([mid + Vector2(-0.8, -0.8), mid + Vector2(0.8, -0.8),
				mid + Vector2(0.8, 0.8), mid + Vector2(-0.8, 0.8)]))
		_add_site(key, zone)
		sites[-1]["quiet"] = true


## One planar facet, or a pair with independently calculated upslope normals at a crooked eave.
func _kpo_roof_face(points: Array[Vector3], col: Color) -> void:
	const UV := Vector2(-1.0, -1.0)
	for i in range(1, points.size() - 1):
		var a := points[0]
		var b := points[i]
		var c := points[i + 1]
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal if normal.y > 0.0 else -normal, col, UV, UV, UV, -1.0)


func _kpo_xyz(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## The mapped long edges define the hipped L. Only the small facade offsets are handled separately.
func _build_kp_obozna(site: Dictionary) -> void:
	var mapped: PackedVector2Array = site["zone"][0]
	var ring := PackedVector2Array([KP_SW, KP_SE, KP_NE, KP_NW, KP_COURT, KP_BACK])
	_mode = M_STONE
	_g = float(map.terrain_height(KP_SW.x, KP_SW.y))
	var eave := _g + KP_EAVE
	var bottom := _ground_under(mapped) - 0.65
	_prism(ring, bottom, _g + 4.8, KP_ARCADE, Color.TRANSPARENT)
	_prism(ring, _g + 4.8, eave, KP_PLASTER, Color.TRANSPARENT)
	kit_cornice_ring(ring, eave - 0.38, PAL_CREAM_STONE, 0.38, 0.48)
	var lip := _ring_out(ring, 0.37)
	var sw := _kpo_xyz(lip[0], eave)
	var se := _kpo_xyz(lip[1], eave)
	var ne := _kpo_xyz(lip[2], eave)
	var nw := _kpo_xyz(lip[3], eave)
	var court := _kpo_xyz(lip[4], eave)
	var back := _kpo_xyz(lip[5], eave)
	var along := (KP_SE - KP_SW).normalized()
	var uphill := (KP_NE - KP_SE).normalized()
	var y := eave + KP_RISE
	var west_ridge := _kpo_xyz(KP_SW.lerp(KP_BACK, 0.5) + along * 6.4, y)
	var elbow := _kpo_xyz(KP_SE.lerp(KP_COURT, 0.5), y)
	var north_ridge := _kpo_xyz(KP_NE.lerp(KP_NW, 0.5) - uphill * 6.1, y)
	_kpo_roof_face([sw, se, elbow, west_ridge], KP_TILE)
	_kpo_roof_face([se, ne, north_ridge, elbow], KP_TILE.darkened(0.05))
	_kpo_roof_face([ne, nw, north_ridge], KP_TILE.darkened(0.10))
	_kpo_roof_face([nw, court, elbow, north_ridge], KP_TILE.darkened(0.08))
	_kpo_roof_face([court, back, west_ridge, elbow], KP_TILE.darkened(0.10))
	_kpo_roof_face([back, sw, west_ridge], KP_TILE.darkened(0.04))

	# The three-axis east centre projects through the eave into a triangular tile gable.
	var width := kit_front(KP_SE, KP_NE)
	var centre := width * 0.495
	var hw := 5.95
	var rise := 3.05
	kit_proud_block(centre - hw, centre + hw, 0.64, bottom, _g + 4.8, KP_ARCADE)
	kit_proud_block(centre - hw, centre + hw, 0.64, _g + 4.8, eave, KP_PLASTER)
	var collision := PackedVector2Array([KP_SW, KP_SE, _w(centre - hw, 0.0), _w(centre - hw, 0.64),
		_w(centre + hw, 0.64), _w(centre + hw, 0.0), KP_NE, KP_NW, KP_COURT, KP_BACK])
	kit_face(0.64)
	kit_pediment(centre, hw, eave, rise, PAL_CREAM_STONE, KP_TILE, 0.21, KP_PLASTER, 0.23)
	var peak := _kpo_xyz(_w(centre, 0.64), eave + rise)
	var tie := _kpo_xyz(_w(centre, -4.05), eave + rise)
	_kpo_roof_face([_kpo_xyz(_w(centre - hw, 0.64), eave), tie, peak], KP_TILE)
	_kpo_roof_face([peak, tie, _kpo_xyz(_w(centre + hw, 0.64), eave)], KP_TILE.darkened(0.06))
	_kpo_square_front(KP_SW, KP_SE, 21)
	_kpo_square_front(KP_BACK, KP_SW, 4)
	_kpo_east_front()
	_kpo_court_front(KP_NE, KP_NW, 3, false)
	_kpo_court_front(KP_COURT, KP_BACK, 17, false)
	_kpo_court_front(KP_NW, KP_COURT, 10, true)
	_kpo_tile_details(eave, west_ridge, elbow, north_ridge)
	_collide(collision)


## The zinc dormers follow the five square-front axes visible above the eave. The
## street slope on Oboźna has flush lights, and the six court dormers face the other way.
func _kpo_tile_details(eave: float, west: Vector3, elbow: Vector3, north: Vector3) -> void:
	var width := kit_front(KP_SW, KP_SE)
	var zinc := KP_ZINC
	kit_night("flats_warm")
	for k in 5:
		var u := (0.125 + 0.176 * k) * width
		var pitch := _kpo_pitch(u, west, elbow)
		kit_barrel_dormer(_w(u, -2.13), _b, eave + pitch * 2.5, 1.85, 1.63, pitch, zinc)
		kit_chimney(u + 3.35, -5.24, eave + pitch * 5.15, 1.30, PAL_WHITE_STONE, 1.58, zinc)
	for f: float in [0.074, 0.199, 0.374, 0.549, 0.728, 0.908]:
		var u := f * width
		var pitch := _kpo_pitch(u, west, elbow)
		kit_pitch_rooflight(Vector3(u, eave + pitch * 1.05, -0.68), Vector2(0.55, 0.78),
				Vector2(0.0, -pitch), zinc, PAL_DARK_STEEL)

	width = kit_front(KP_SE, KP_NE)
	for f: float in [0.15, 0.226, 0.30, 0.37, 0.63, 0.703, 0.775, 0.85]:
		var u := f * width
		var pitch := _kpo_pitch(u, elbow, north)
		kit_pitch_rooflight(Vector3(u, eave + pitch * 1.74, -1.37), Vector2(0.79, 1.04),
				Vector2(0.0, -pitch), zinc, PAL_GLASS_NAVY)

	width = kit_front(KP_NW, KP_COURT)
	for k in 6:
		var u := width * (0.31 + 0.104 * k)
		var pitch := _kpo_pitch(u, north, elbow)
		kit_peak_dormer(_w(u, -1.85), _b, eave + pitch * 2.22 - 0.06, 1.65, 1.88, pitch, zinc, PAL_GLASS_DARK)
	for f: float in [0.235, 0.407, 0.585, 0.810]:
		var u := width * f
		var pitch := _kpo_pitch(u, north, elbow)
		kit_chimney(u, -4.59, eave + pitch * 4.58, 1.39, PAL_WHITE_STONE, 1.38, zinc)


## The eave projects 0.37 m. Project the ridge into the current front's frame to
## place dressings on the actual two pitches even where the mapped wing tapers.
func _kpo_pitch(u: float, crest_a: Vector3, crest_b: Vector3) -> float:
	var a := _local(Vector2(crest_a.x, crest_a.z))
	var b := _local(Vector2(crest_b.x, crest_b.z))
	var across := lerpf(a.y, b.y, clampf(inverse_lerp(a.x, b.x, u), 0.0, 1.0))
	return KP_RISE / (0.37 - across)


## The accent axes sit between groups of three plain bays, above the round stone shop openings.
func _kpo_square_front(start: Vector2, end: Vector2, count: int) -> void:
	var width := kit_front(start, end)
	kit_night("flats_warm")
	kit_flat(7.0, true)  # Profile: flats_warm
	kit_use(Use.FLAT)
	var margin := 1.1 if count > 4 else 0.38
	var axes := _spread(margin, width - margin, count)
	kit_ledge(0.10, width - 0.10, _g + 4.70, 0.24, PAL_CREAM_STONE, 0.18)
	kit_ledge(0.10, width - 0.10, _g + 0.19, 0.23, PAL_GREY_STONE, 0.13)
	var pier := 0.14
	for i in count:
		var u: float = axes[i]
		var accent := i % 4 == 0 if count > 4 else i in [0, 3]
		var half := 0.96 if count > 4 else 0.81
		var spring := _g + 2.83
		var sill := _g + 0.48
		if u - half - 0.27 > pier:
			kit_bands(pier, u - half - 0.27, _g + 0.17, _g + 4.77, 0.76, KP_ARCADE)
		pier = u + half + 0.27
		kit_round_window(_w(u, 0.0), _a, _b, sill, spring, half, PAL_WARM_GRANITE,
				PAL_GLASS_DARK, 0.22, M_PAVILION + 0.96875)
		if i % 3 != 1:
			kit_face(0.08)
			kit_shop_pane(u, sill + 0.03, spring + 0.03, half - 0.08, PAL_OAK, PAL_GLASS_DARK, KP_SHOP_AMBER)
			kit_face(0.0)
		if accent:
			kit_proud_block(u - 1.22, u + 1.22, 0.19, _g + 4.94, _g + KP_EAVE - 0.42, KP_PLASTER.lightened(0.10))
			kit_face(0.19)
			kit_french_balcony(u, _g + 5.34, 2.85, 0.65, PAL_WHITE_STONE, PAL_IRON, PAL_GLASS_STEEL, PAL_CREAM_STONE)
			kit_ledge(u - 0.91, u + 0.91, _g + 8.29, 0.19, PAL_CREAM_STONE, 0.29)
			kit_casement(u, _g + 9.92, 1.83, 0.64, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, true, PAL_CREAM_STONE)
			kit_face(0.0)
		else:
			kit_casement(u, _g + 5.74, 2.32, 0.62, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, true, PAL_CREAM_STONE)
			kit_casement(u, _g + 9.92, 1.83, 0.62, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, true, PAL_CREAM_STONE)
	if pier < width - 0.14:
		kit_bands(pier, width - 0.14, _g + 0.17, _g + 4.77, 0.76, KP_ARCADE)


## Oboźna slopes away from the square. The upper rows stay level above its plinth and entry.
func _kpo_east_front() -> void:
	var width := kit_front(KP_SE, KP_NE)
	kit_night("flats_warm")
	kit_flat(7.0, true)  # Profile: flats_warm
	kit_use(Use.FLAT)
	var middle := width * 0.495
	kit_ledge(0.1, middle - 6.04, _g + 4.71, 0.2, PAL_CREAM_STONE, 0.16)
	kit_ledge(middle + 6.04, width - 0.1, _g + 4.71, 0.2, PAL_CREAM_STONE, 0.16)
	kit_face(0.64)
	kit_ledge(middle - 5.91, middle + 5.91, _g + 4.71, 0.2, PAL_CREAM_STONE, 0.16)
	kit_ledge(middle - 5.91, middle + 5.91, _g + KP_EAVE - 0.33, 0.33, PAL_CREAM_STONE, 0.23)
	var axes := _spread(0.2, width - 0.7, 13)
	for i in axes.size():
		var u := float(axes[i])
		var accent := i in [5, 6, 7]
		kit_face(0.64 if accent else 0.0)
		if i == 6:
			var at := _w(u, 0.64)
			var foot: float = map.terrain_height(at.x, at.y)
			kit_round_window(at, _a, _b, foot + 0.08, _g + 2.76, 1.42, PAL_WARM_GRANITE,
					PAL_DARK_DOOR, 0.26, M_STONE)
		else:
			kit_casement(u, _g + 0.96, 2.13, 0.57, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
		if accent:
			kit_french_balcony(u, _g + 5.34, 2.85, 0.67, PAL_WHITE_STONE, PAL_IRON, PAL_GLASS_STEEL, PAL_CREAM_STONE)
			kit_ledge(u - 0.93, u + 0.93, _g + 8.28, 0.17, PAL_CREAM_STONE, 0.26)
		else:
			kit_casement(u, _g + 5.74, 2.32, 0.64, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, true, PAL_CREAM_STONE)
		kit_casement(u, _g + 9.92, 1.83, 0.62, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.CROSS, true, PAL_CREAM_STONE)
	kit_face(0.64)
	for d: float in [-5.35, -1.87, 1.75, 5.2]:
		kit_pilaster(middle + d, _g + 5.03, _g + KP_EAVE - 0.35, KP_PLASTER.lightened(0.15), 0.35, 0.12)


## The court keeps the same floors and quiet bay rhythm as the adjoining street wings.
func _kpo_court_front(start: Vector2, end: Vector2, count: int, has_portal: bool) -> void:
	var width := kit_front(start, end)
	kit_night("flats_warm")
	kit_flat(6.5, true)  # Profile: flats_warm
	kit_use(Use.FLAT)
	kit_ledge(0.08, width - 0.08, _g + 4.71, 0.20, PAL_CREAM_STONE, 0.11)
	var axes := _spread(0.9, width - 0.9, count)
	for i in axes.size():
		var u := float(axes[i])
		if has_portal and i == 6:
			kit_round_window(_w(u, 0.0), _a, _b, _g + 0.03, _g + 2.66, 1.26, PAL_WARM_GRANITE, PAL_DARK_DOOR, 0.18, M_STONE)
		else:
			kit_casement(u, _g + 0.9, 2.49, 0.64, PAL_CREAM_STONE, PAL_GLASS_DARK, Bars.MULLION, false)
		kit_panes([u], [_g + 5.69, _g + 9.89], 1.26, 1.98, PAL_GLASS_STEEL)


## A roof inset with real inner parapet walls and a thin coping on an irregular mapped plan.
func _kpo_deck(ring: PackedVector2Array, deck: float, top: float, wall: Color, roof: Color) -> void:
	var inner := _ring_out(ring, -0.36)
	_cap(kit_ccw(inner), deck, roof)
	_strip(inner, ring, top, PAL_ALUMINIUM)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, top, -_out(inner, a, b), wall.darkened(0.24))


## Stepped roofs leave a lower dark deck visible between the raised, separately capped fields.
func _build_kp_sewerynow_tall(site: Dictionary) -> void:
	var mapped: PackedVector2Array = site["zone"][0]
	var ring := _kpo_tall_notch(_simplify(mapped, 0.83))
	_mode = M_STONE
	_g = float(map.terrain_height(-414.0, -569.0))
	var bottom := _ground_under(mapped) - 0.65
	var deck := _g + KP_TALL_DECK
	var rim := deck + 0.75
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var south_party := out.y > 0.74 and a.distance_to(b) > 32.0
		_wall(a, b, bottom, rim, out, KP_FIRE_BRICK if south_party else KP_FIRE_PLASTER)
	_kpo_deck(ring, deck, rim, KP_FIRE_PLASTER, PAL_ROOF_DARK.darkened(0.12))
	kit_front(Vector2(-418.7, -564.6), Vector2(-381.8, -579.7))
	# the low roof between the two east wings, and the wings' own dark slopes that fall to it
	_prism(PackedVector2Array(KP_TALL_NOTCH), bottom, _g + 7.4, KP_FIRE_PLASTER, PAL_ROOF_DARK)
	var back := 24.2
	for arm: Array in [[-0.45, -6.6], [-19.0, -14.6]]:  # the outer wall's v, the notch wall's v
		var high := deck + 1.5
		var low := deck + 0.12
		var a := _w(back, arm[0])
		var b := _w(39.4, arm[0])
		var c := _w(39.4, arm[1])
		var d := _w(back, arm[1])
		var n := Vector3((c - b).normalized().x * 0.2, 1.0, (c - b).normalized().y * 0.2).normalized()
		_quad(Vector3(a.x, high, a.y), Vector3(b.x, high, b.y), Vector3(c.x, low, c.y), Vector3(d.x, low, d.y), n, PAL_ROOF_DARK)
		var wall_out := (b - c).normalized()
		_wall(a, b, deck, high + 0.35, wall_out, KP_FIRE_BRICK if arm[0] > -1.0 else KP_FIRE_PLASTER)
		_wall(b, c, deck, deck + 0.8, _a, KP_FIRE_PLASTER)
	var fold := _lrect(Rect2(13.4, -6.0, 9.3, 4.45))
	_prism(fold, deck, deck + 0.16, PAL_ROOF_DARK, Color.TRANSPARENT)
	_gable(13.4, 22.7, -3.775, 2.225, deck + 0.16, 0.86, KP_FIRE_PLASTER, PAL_ROOF_DARK)
	var west := _lrect(Rect2(1.45, -6.41, 7.2, 5.15))
	_prism(west, deck, deck + 0.47, KP_FIRE_PLASTER, Color.TRANSPARENT)
	_kpo_deck(west, deck + 0.22, deck + 0.47, KP_FIRE_PLASTER, PAL_ROOF_DARK.darkened(0.17))
	_kpo_tall_roof(deck)
	_kpo_tall_fronts(ring)
	_collide(mapped)  # the block whole: the low roof fills the well at street level


## The map draws the block whole; the 3D view and the laser roofs show a light well 7 m wide cut into its
## east end down to a low roof. The well's corners go into the outline, on the edge that faces east.
func _kpo_tall_notch(ring: PackedVector2Array) -> PackedVector2Array:
	var cut := PackedVector2Array()
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		cut.append(a)
		if _out(ring, a, b).x > 0.8 and a.distance_to(b) > 15.0:
			var well := PackedVector2Array(KP_TALL_NOTCH)
			if a.distance_squared_to(well[0]) > a.distance_squared_to(well[3]):
				well.reverse()
			cut.append_array(well)
	return cut


## Pale stacks run along the dark sections and leave the east shoulder's centre open.
func _kpo_tall_roof(deck: float) -> void:
	for u: float in [2.55, 4.55, 6.75]:
		kit_chimney(u, -2.2, deck + 0.22, 1.12, PAL_CREAM_STONE, 0.95, PAL_ROOF_PALE)
	for u: float in [24.75, 29.5, 34.2, 38.3]:
		kit_chimney(u, -0.9, deck + 0.9, 1.1, PAL_CREAM_STONE, 1.9, PAL_ROOF_PALE)
	for u: float in [25.6, 30.1, 35.7]:
		kit_chimney(u, -18.4, deck + 0.9, 0.91, PAL_PALE_CONCRETE, 1.9, PAL_ROOF_PALE)
	_prism(_lrect(Rect2(22.9, -12.95, 4.15, 3.45)), deck, deck + 1.36,
			PAL_PALE_CONCRETE, PAL_ROOF_DARK.lightened(0.10))


## The party walls have only scattered ventilation holes. The lightwell walls carry the flats.
func _kpo_tall_fronts(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var start := ring[i]
		var end := ring[(i + 1) % ring.size()]
		var out := _out(ring, start, end)
		var width := kit_front_out(start, end, out)
		kit_night("flats_warm")
		kit_flat(5.6, true)  # Profile: flats_warm
		kit_use(Use.FLAT)
		if width > 23.0:
			for k in 14:  # small holes, no two in one line: the 3D view's party walls
				var u := width * (0.06 + 0.88 * fmod(0.37 + k * 0.618, 1.0))
				kit_panes([u], [_g + 4.2 + 1.62 * k], 0.36, 0.95, PAL_DARK_DOOR, 0.05, false)
			continue
		if width < 3.0:
			continue
		var axes := _spread(0.45, width - 0.45, maxi(1, roundi(width / 3.35)))
		if width > 17.0:
			axes = [2.0, 5.05, width - 2.0]
		for level in 8:
			var y := _g + 1.2 + 3.33 * level
			for u: float in axes:
				kit_casement(u, y, 1.7, 0.58, PAL_WHITE_STONE, PAL_GLASS_STEEL, Bars.MULLION, true)


## The slab's rear notch remains open all the way to its pale metal roof.
func _build_kopernika_block(site: Dictionary) -> void:
	var mapped: PackedVector2Array = site["zone"][0]
	var ring := _simplify(mapped, 0.75)
	_mode = M_STONE
	_g = float(map.terrain_height(-352.5, -487.0))
	var deck := _g + KP_BLOCK_DECK
	var rim := deck + 0.58
	_prism(ring, _ground_under(mapped) - 0.65, rim, KP_BLOCK_PLASTER, Color.TRANSPARENT)
	_kpo_deck(ring, deck, rim, KP_BLOCK_PLASTER, KP_BLOCK_METAL)
	kit_front(Vector2(-329.2, -506.8), Vector2(-356.4, -495.1))
	var rail := _lrect(Rect2(1.8, -7.35, 24.5, 6.0))
	_prism(rail, deck, deck + 0.22, PAL_ROOF_PALE, KP_BLOCK_METAL.lightened(0.08))
	_kpo_block_roof(deck)
	_kpo_block_fronts(ring)
	_collide(ring)


## Keep the sheet roof pale. The rear wings have scattered rusty laps and small stacks.
func _kpo_block_roof(deck: float) -> void:
	for u: float in [4.10, 8.35, 12.5, 17.55, 22.65]:
		kit_chimney(u, -4.35, deck + 0.22, 0.68, PAL_PALE_CONCRETE, 0.87, PAL_ROOF_PALE)
	for point: Vector2 in [Vector2(2.2, -12.4), Vector2(7.5, -15.8), Vector2(6.15, -20.9),
			Vector2(9.7, -23.0), Vector2(25.4, -12.1), Vector2(24.8, -20.9)]:
		kit_chimney(point.x, point.y, deck, 0.83, PAL_PALE_CONCRETE, 1.12, PAL_ALUMINIUM)
	_prism(_lrect(Rect2(7.5, -10.95, 3.1, 3.2)), deck, deck + 0.94, PAL_PALE_CONCRETE, PAL_ROOF_PALE)
	var oxide := KP_BLOCK_METAL.lerp(PAL_NEW_COPPER, 0.48)
	for u: float in [1.8, 3.1, 5.45, 6.7, 8.9, 23.85, 25.1]:
		for k in 5:
			var v := -10.7 - k * 2.48 + sin(u * 4.1 + k) * 0.56
			_roof_flat(_lrect(Rect2(u, v, 0.46 + 0.14 * (k % 3), 0.38 + 0.1 * (k % 2))),
					deck + 0.035, oxide.lightened(0.05 * (k % 2)))
	for u: float in [1.45, 4.65, 8.05, 24.85, 27.20]:
		_roof_flat(_lrect(Rect2(u, -22.85, 0.08, 13.6)), deck + 0.065, KP_BLOCK_METAL.darkened(0.13))


## Five columns face the square. Put the dressed portal and bracketed balconies on Kopernika.
func _kpo_block_fronts(ring: PackedVector2Array) -> void:
	for i in ring.size():
		var start := ring[i]
		var end := ring[(i + 1) % ring.size()]
		var out := _out(ring, start, end)
		var width := kit_front_out(start, end, out)
		kit_night("flats_warm")
		kit_flat(6.0, true)  # Profile: flats_warm
		kit_use(Use.FLAT)
		if width < 3.2:
			continue
		var north := out.y < -0.80 and width > 29.0
		var west := out.x < -0.79 and width > 18.0
		var count := 8 if north else (5 if west else maxi(1, roundi(width / 4.2)))
		var axes := _spread(0.55, width - 0.55, count)
		if north:
			_kpo_block_entry(width, axes)
		if west:
			var band := _g + KP_BLOCK_DECK - 1.64
			kit_proud_block(0.07, width - 0.07, 0.042, band, _g + KP_BLOCK_DECK + 0.46,
					KP_BLOCK_PLASTER.darkened(0.16))
			for k in range(1, 5):
				var seam := 0.55 + (width - 1.1) * k / 5.0
				kit_proud_block(seam - 0.043, seam + 0.043, 0.032, _g + 0.16, band,
						KP_BLOCK_PLASTER.darkened(0.13))
		for level in range(1 if north else 0, 6):
			var y := _g + 1.03 + (3.45 if level > 0 else 0.0) + 3.82 * maxi(0, level - 1)
			for k in count:
				var u := float(axes[k])
				if north or west:
					var has_balcony := north and k in [1, 3, 6] and level in [2, 3, 4]
					kit_casement(u, y, 1.61 if has_balcony else 1.45, 0.62, PAL_WHITE_STONE,
							PAL_GLASS_DARK, Bars.MULLION if north else Bars.NONE, north)
					if has_balcony:
						kit_balcony_run(u - 1.12, u + 1.12, y - 0.08, Rail.PICKET, PAL_IRON, PAL_WARM_GRANITE, 0.91)
						if level == 2:
							for offset: float in [-0.73, 0.73]:
								kit_proud_block(u + offset - 0.09, u + offset + 0.09, 0.49, y - 0.63, y - 0.26,
										PAL_WARM_GRANITE.darkened(0.12))
				else:
					kit_panes([u], [y], 1.08, 1.43, PAL_GLASS_STEEL)


## A triangular stone hood and engaged piers frame the wooden doors, between warm shop panes.
func _kpo_block_entry(width: float, axes: Array) -> void:
	var centre: float = axes[3]
	var ground: float = map.terrain_height(_w(centre, 0.0).x, _w(centre, 0.0).y)
	kit_ledge(0.13, width - 0.13, _g + 4.01, 0.22, PAL_WARM_GRANITE, 0.17)
	for k in axes.size():
		var u := float(axes[k])
		if k == 3:
			kit_door(u, ground + 0.09, 2.66, 1.00, PAL_WARM_GRANITE, PAL_OAK)
			kit_pilaster(u - 1.25, ground + 0.02, ground + 2.94, PAL_WARM_GRANITE, 0.35, 0.20)
			kit_pilaster(u + 1.25, ground + 0.02, ground + 2.94, PAL_WARM_GRANITE, 0.35, 0.20)
			kit_pediment(u, 1.50, ground + 2.96, 0.51, PAL_WARM_GRANITE, PAL_GREY_STONE, 0.39)
		elif k in [2, 4, 5]:
			kit_shop_pane(u, ground + 0.19, ground + 2.7, 0.82, PAL_OAK, PAL_GLASS_DARK, KP_SHOP_CREAM)
		else:
			kit_casement(u, ground + 0.91, 1.72, 0.68, PAL_WHITE_STONE, PAL_GLASS_DARK, Bars.CROSS, true)
