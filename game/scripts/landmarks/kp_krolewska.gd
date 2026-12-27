extends "res://scripts/landmarks/shared.gd"
## Krakowskie Przedmieście 9 and the Traugutta block. The mapped perimeters
## keep the office walls and the two open yards in their street positions.

const DEPT_CORNERS: Array[int] = [14, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
const DEPT_DECK := 13.35
const DEPT_STREETS := {0: ["north", 34], 1: ["east", 9], 11: ["west", 9]}
const DEPT_YARD_BAYS: Array[int] = [4, 5, 9, 4, 5, 4, 9, 5, 5]
const TRAUGUTTA_AT := Vector2(-561.5, -549.5)
const TRAUGUTTA_DECK := 19.80
const TRAUGUTTA_STRING := 8.10
const TRAUGUTTA_SILLS: Array[float] = [1.92, 5.08, 8.52, 13.18, 16.56]
const TRAUGUTTA_HEIGHTS: Array[float] = [2.02, 2.06, 3.15, 2.02, 1.97]


func _find_departament() -> void:
	var outline := _landmark("Departament Wojskowej Służby Zdrowia")
	if not outline.is_empty() and outline.size() != 15:
		push_error("departament: review the corner indices against the mapped outline")
		return
	_add_site("departament", [outline])


func _find_traugutta_block() -> void:
	var outline := _tallest_at(TRAUGUTTA_AT)
	if outline.is_empty():
		return
	if outline.size() != 15 or not outline[5].is_equal_approx(Vector2(-579.2, -552.7)):
		push_error("traugutta_block: review the front indices against building 2435")
		return
	_add_site("traugutta_block", [outline])
	sites[-1]["quiet"] = true


## One level roof over the street bar and three southward wings.
func _build_departament(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var ring := PackedVector2Array()
	for index: int in DEPT_CORNERS:
		ring.append(outline[index])
	kit_reel_site("departament")
	var deck := _g + DEPT_DECK
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var width := kit_front_out(a, b, out)
		if DEPT_STREETS.has(i):
			var street: Array = DEPT_STREETS[i]
			_departament_street(width, street[1], street[0])
			_wall(a, b, _g - 0.50, deck, out, PAL_GREY_STONE)
		else:
			_departament_yard(width, DEPT_YARD_BAYS[i - 2], i)
			_wall(a, b, _g - 0.50, deck, out, PAL_CREAM_STONE.lerp(PAL_GREY_STONE, 0.35))
	kit_reel_site("")
	_kpk_flat_roof(ring, deck, 0.65, PAL_GREY_STONE, PAL_PALE_CONCRETE)
	_departament_plant(ring, deck)
	_collide(ring)


## Traugutta's upper stone and the warmer two-storey base follow the same plan.
func _build_traugutta_block(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	_g = _ground_under(outline)
	_mode = M_STONE
	var ring := PackedVector2Array(outline)
	ring.remove_at(6)  # The middle point of the street wall is on its straight run.
	var deck := _g + TRAUGUTTA_DECK
	kit_reel_site("traugutta_block")
	var width := kit_front_out(outline[5], outline[7], _out(outline, outline[5], outline[6]))
	_traugutta_street(width)
	_traugutta_rear(outline)
	kit_reel_site("")
	_prism(ring, _g - 0.48, _g + TRAUGUTTA_STRING, PAL_SANDSTONE, Color.TRANSPARENT)
	_prism(ring, _g + TRAUGUTTA_STRING, deck, PAL_CREAM_STONE, Color.TRANSPARENT)
	kit_ledge_ring(ring, _g + 0.76, 0.30, PAL_GREY_GRANITE, 0.17)
	kit_ledge_ring(ring, _g + TRAUGUTTA_STRING - 0.22, 0.24, PAL_WARM_GRANITE, 0.18)
	_kpk_flat_roof(ring, deck, 0.46, PAL_CREAM_STONE, PAL_PALE_CONCRETE)
	kit_front_out(outline[5], outline[7], _out(outline, outline[5], outline[6]))
	_lbox(16.0, -6.2, 12.4, 2.30, deck, deck + 1.24, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY.lightened(0.09))
	for at: Vector2 in [Vector2(3.8, -10.0), Vector2(6.4, -11.4), Vector2(13.3, -10.5),
			Vector2(17.5, -11.2), Vector2(22.6, -10.4), Vector2(28.1, -11.9)]:
		_lbox(at.x, at.y, 0.36, 0.42, deck, deck + 0.53, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY)
	_collide(ring)


## A closed rim, with the deck meeting the foot of its inner wall.
func _kpk_flat_roof(ring: PackedVector2Array, deck: float, upstand: float, stone: Color, coping: Color) -> void:
	var inner := _ring_out(ring, -0.48)
	var top := deck + upstand
	_cap(inner, deck, PAL_ROOF_DARK)
	_prism(ring, deck, top, stone, Color.TRANSPARENT)
	for i in inner.size():
		var a := inner[i]
		var b := inner[(i + 1) % inner.size()]
		_wall(a, b, deck, top, -_out(inner, a, b), PAL_GREY_GRANITE)
	_strip(inner, ring, top, coping)
	kit_ledge_ring(ring, deck - 0.41, 0.24, coping, 0.24)


## The central lift head, round end heads and the little vents in two roof rows.
func _departament_plant(ring: PackedVector2Array, deck: float) -> void:
	kit_front_out(ring[0], ring[1], _out(ring, ring[0], ring[1]))
	var lift := _lpoly([[47.4, -11.2], [48.7, -8.6], [61.4, -8.6], [64.1, -10.8],
			[64.1, -14.2], [62.2, -15.3], [49.7, -15.3], [47.4, -13.3]])
	_prism(lift, deck, deck + 2.1, PAL_DARK_STEEL, PAL_ROOF_GREY)
	for u: float in [8.2, 104.5]:
		_prism(_circle(_w(u, -10.7), 3.1, 10), deck, deck + 1.45, PAL_DARK_STEEL, PAL_ROOF_GREY)
		var duct := u + (2.2 if u < 10.0 else -2.2)
		_lbox(duct, -17.20, 0.46, 4.10, deck, deck + 0.79, PAL_ALUMINIUM, M_STONE, PAL_ROOF_PALE)
		for v: float in [-22.5, -25.4, -27.9]:
			_lbox(u - 1.5, v, 0.56, 0.48, deck, deck + 0.58, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY)
	for k in 29:
		var u := 5.4 + k * 3.64
		_lbox(u, -3.70, 0.55, 0.48, deck, deck + 0.67, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY)
		if k >= 2 and k <= 26:
			_lbox(u + 0.48, -7.28, 0.46, 0.48, deck, deck + 0.59, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY)
	_lbox(55.0, -20.0, 0.84, 0.62, deck, deck + 0.95, PAL_DARK_STEEL, M_STONE, PAL_ROOF_GREY)
	_lbox(58.8, -18.2, 1.05, 0.43, deck, deck + 0.58, PAL_ALUMINIUM, M_STONE, PAL_ROOF_PALE)


## The stone grid carries from Krakowskie round both street corners. The ground
## openings differ: tall café panes to the east and low office panes elsewhere.
func _departament_street(width: float, count: int, face: String) -> void:
	var rhythm: Array[float] = []
	rhythm.resize(count)
	rhythm.fill(1.0)
	var cols := kit_rhythm(0.0, width, rhythm)
	var pitch := width / count
	var piers: Array[float] = []
	for i in range(1, count):
		piers.append(i * pitch)
	var stone := PAL_GREY_STONE
	var trim := stone.lightened(0.17)
	var cool_glass := PAL_GLASS_NAVY.lerp(PAL_GLASS_STEEL, 0.25)
	var cafe := face == "east"
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	kit_use(Use.OFFICE)
	kit_ledge(0.08, width - 0.08, _g + 3.45, 0.24, trim, 0.27)
	kit_shade(0.09, width - 0.09, _g + 3.45, 0.16, stone, 0.08)
	kit_proud_lesenes(piers, _g + 4.15, _g + 13.08, 0.27, 0.17, trim)
	for row in 3:
		var sill := _g + 4.40 + row * 2.95
		kit_ledge(0.06, width - 0.06, sill - 0.25, 0.15, trim, 0.22)
		kit_shade(0.08, width - 0.08, sill - 0.25, 0.12, stone, 0.08)
		for bay in cols.size():
			var u := cols[bay]
			kit_reel_tag(face, row + 1, bay)
			kit_casement(u, sill, 1.98 if row == 0 else 1.84, 0.88,
					PAL_WHITE_STONE, cool_glass, Bars.MULLION, false)
			if row == 0:
				kit_face(0.19)
				kit_railing(u - 0.93, u + 0.93, sill - 0.10, sill + 0.45, PAL_IRON, 0.48, 0.042)
				kit_face(0.0)
	if cafe:
		kit_use(Use.RETAIL)
	for bay in cols.size():
		var u := cols[bay]
		var at := _w(u, 0.0)
		var foot := maxf(map.terrain_height(at.x, at.y), _g)
		kit_reel_tag(face, 0, bay)
		if cafe:
			kit_shopfront(u, foot + 0.06, _g + 2.98, pitch * 0.37,
					PAL_IRON, PAL_GLASS_NAVY, PAL_DARK_STEEL, PAL_IRON)
		else:
			kit_casement(u, foot + 0.48, 1.40, 0.82, PAL_GREY_GRANITE,
					PAL_GLASS_DARK, Bars.NONE, false)
	if cafe:
		kit_reel_tag(face, 0, 7)
		kit_face(0.15)
		kit_letters("KAWA", cols[7], _g + 3.08, 0.27, PAL_GOLD.lightened(0.30), M_LAMP)
		kit_face(0.0)


## Smaller paired panes and light render give the yards a quieter rhythm.
func _departament_yard(width: float, count: int, face: int) -> void:
	var rhythm: Array[float] = []
	rhythm.resize(count)
	rhythm.fill(1.0)
	var cols := kit_rhythm(0.12, width - 0.12, rhythm)
	var side := "yard_%d" % face
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	kit_use(Use.OFFICE)
	for row in 4:
		var sill := _g + 1.82 + row * 2.87
		for bay in cols.size():
			var u := cols[bay]
			var at := _w(u, 0.0)
			var y := maxf(sill, map.terrain_height(at.x, at.y) + 0.40)
			kit_reel_tag(side, row, bay)
			if count == 9:
				kit_panes([u - 0.40, u + 0.40], [y], 0.60, 1.46, PAL_GLASS_NAVY)
			else:
				kit_panes([u], [y], 1.26, 1.46, PAL_GLASS_NAVY)


## Paired openings above the raised street door, with a taller third floor.
func _traugutta_street(width: float) -> void:
	var cols := kit_rhythm(0.45, width - 0.45, [1, 1, 1, 1, 1, 1, 1, 1, 1])
	kit_flat(0.0)  # Profile: office_rows
	kit_night("office_rows")
	kit_use(Use.OFFICE)
	kit_lesenes(0.45, width - 0.45, _g + 8.36, _g + 19.20, 10,
			PAL_PALE_CONCRETE, 0.24)
	kit_shade(0.10, width - 0.10, _g + TRAUGUTTA_DECK - 0.40, 0.18, PAL_CREAM_STONE)
	for row in TRAUGUTTA_SILLS.size():
		var sill := _g + TRAUGUTTA_SILLS[row]
		for bay in cols.size():
			if row == 0 and bay == 4:
				continue
			var u := cols[bay]
			kit_reel_tag("north", row, bay)
			for leaf: float in [u - 0.57, u + 0.57]:
				kit_casement(leaf, sill, TRAUGUTTA_HEIGHTS[row], 0.43, PAL_DARK_STEEL,
						PAL_GLASS_STEEL, Bars.NONE, false)
			if row >= 2:
				kit_ledge(u - 1.14, u + 1.14, sill - 0.15, 0.09, PAL_PALE_CONCRETE, 0.14)
			if row == 2:
				kit_face(0.18)
				kit_railing(u - 1.0, u + 1.0, sill - 0.04, sill + 0.63, PAL_IRON, 0.30, 0.04)
				kit_face(0.0)
	var u := cols[4]
	var landing := _g + 1.67
	var foot := _w(u, 3.65)
	var foot_y: float = map.terrain_height(foot.x, foot.y)
	kit_reel_tag("north", 0, 4)
	kit_display_window(u, landing, landing + 2.88, 0.97, PAL_BRONZE, PAL_GLASS_NAVY, true, true)
	kit_proud_block(u - 1.28, u + 1.28, 0.89, foot_y - 0.18, landing, PAL_GREY_GRANITE, 1)
	kit_stair_flight(foot, _w(u, 0.89), foot_y, landing, 2.56, 9,
			PAL_GREY_GRANITE, StairSide.CLOSED, StairSide.CLOSED, 0.0, PAL_GREY_GRANITE,
			foot_y - 0.24, 3)
	_collide(PackedVector2Array([_w(u - 1.28, 0.0), _w(u - 1.28, 3.3), _w(u + 1.28, 3.3), _w(u + 1.28, 0.0)]), false)


## Both long rear wall segments repeat the street pairs. The short ends have
## one punched stack each, between their shallow corner steps.
func _traugutta_rear(outline: PackedVector2Array) -> void:
	for edge: int in [2, 9, 12, 14]:
		var a := outline[edge]
		var b := outline[(edge + 1) % outline.size()]
		var width := kit_front_out(a, b, _out(outline, a, b))
		var rhythm := [1]
		if edge == 12:
			rhythm = [1, 1, 1, 1]
		elif edge == 14:
			rhythm = [1, 1, 1, 1, 1]
		var cols := kit_rhythm(0.27, width - 0.27, rhythm)
		kit_flat(0.0)  # Profile: office_rows
		kit_night("office_rows")
		kit_use(Use.OFFICE)
		for row in TRAUGUTTA_SILLS.size():
			if edge == 2 and row < 2:
				continue  # Trees mask the foot of the western end in the orbit.
			var sill := _g + TRAUGUTTA_SILLS[row]
			for bay in cols.size():
				var u: float = cols[bay]
				kit_reel_tag("rear_%d" % edge, row, bay)
				kit_panes([u - 0.48, u + 0.48], [sill], 0.73, TRAUGUTTA_HEIGHTS[row], PAL_GLASS_NAVY)
