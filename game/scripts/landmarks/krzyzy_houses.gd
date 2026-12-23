extends "res://scripts/landmarks/shared.gd"
## The houses round plac Trzech Krzyży that had no model of their own (2026-12-22): the south end,
## from Hoża 1 past the netted ruin and the post-war blocks of Mokotowska to the old palace under a
## blue roof, and the white corner by Nowy Świat. One site per address, shapes from the 3D view and
## the 2018 laser heights, fronts from 2026 street photos (docs/landmarks/specs/<key>.md). Rings run
## south-west, south-east, north-east, north-west; heights are metres over the house's lowest ground.
const TK_CLEAR := Color(0, 0, 0, 0)
const TK_GLASS := Color("#4a5862")
const TK_WHITE := Color("#eceae4")
const TK_FELT := Color("#6b6f72")
const TK_SHOP := Color("#46535a")

## Hoża 1: the light well in the south wall takes four corners (1 to 4), so the edges are not one per side.
const HOZA1: PackedVector2Array = [Vector2(-132.1, 694.2), Vector2(-124.5, 691.7), Vector2(-126.0, 687.0), Vector2(-122.7, 685.9),
		Vector2(-121.2, 690.6), Vector2(-111.8, 687.6), Vector2(-111.6, 677.1), Vector2(-113.2, 676.0), Vector2(-137.0, 683.9),
		Vector2(-134.9, 691.3)]
const HOZA1_WALL := Color("#d3c6b0")
const HOZA1_BASE := Color("#c9bda9")
const HOZA1_BRICK := Color("#c08f80")
const HOZA1_ROOF := Color("#6a7074")
const HOZA1_CORNICE := 28.2
const HOZA1_TOP := 31.2
const HOZA1_SHOP := 4.7
const HOZA1_STOREY := 3.85

const RUIN: PackedVector2Array = [Vector2(-128.9, 717.3), Vector2(-112.5, 712.5), Vector2(-111.9, 688.0), Vector2(-125.2, 692.3)]
const RUIN_WALL := Color("#5e4138")
const RUIN_NET := Color("#33302e")
const RUIN_HOLE := Color("#1f1d1c")
const RUIN_ROOF := Color("#54504c")
const RUIN_EAVE := 16.2

const M71: PackedVector2Array = [Vector2(-149.3, 733.8), Vector2(-117.2, 724.1), Vector2(-120.0, 714.8), Vector2(-152.3, 724.5)]
const M71_STREET: PackedVector2Array = [Vector2(-117.2, 724.1), Vector2(-113.0, 722.8), Vector2(-112.4, 712.6), Vector2(-120.0, 714.8)]
const M71_WALL := Color("#d5c6ab")
const M71_PANEL := Color("#dad6cc")
const M71_TOP := 21.7
const M71_ROOF := 24.4
const M71_FIRST := 4.3
const M71_STOREY := 2.92

const M67: PackedVector2Array = [Vector2(-138.0, 788.2), Vector2(-123.1, 785.2), Vector2(-133.0, 747.5), Vector2(-147.8, 751.2)]
const M67_LOW: PackedVector2Array = [Vector2(-123.1, 785.2), Vector2(-116.2, 783.9), Vector2(-115.8, 779.0), Vector2(-124.7, 779.6)]
const M67_WALL := Color("#d9c9ae")
const M67_BROWN := Color("#6b4b3b")
const M67_GREY := Color("#a9a59f")
const M67_TOP := 34.9
const M67_FIRST := 5.6
const M67_STOREY := 2.9
const M67_FLOORS := 10

const M69_AT := Vector2(-124.0, 743.6)
const M69_R := 6.9
const M69_WALL := Color("#d8c5a6")

## The palace's roof is one ring of slopes: grey sheet from the eaves to a break, blue glass from
## there to the foot of the tall block. Outer, break and inner corners, from the south-west round.
const M64_LOW: PackedVector2Array = [Vector2(-98.0, 715.2), Vector2(-84.2, 716.0), Vector2(-79.4, 749.9), Vector2(-66.6, 748.0),
		Vector2(-75.1, 693.6), Vector2(-97.5, 697.0)]
const M64_EAVE := 12.9
const M64_BREAK := 16.5
const M64_INNER := 18.4
const M64_TALL: PackedVector2Array = [Vector2(-98.8, 753.4), Vector2(-79.3, 750.1), Vector2(-84.2, 716.0), Vector2(-98.0, 715.2)]
const M64_PLATEAU: PackedVector2Array = [Vector2(-95.0, 752.75), Vector2(-83.2, 750.75), Vector2(-87.4, 720.0), Vector2(-94.5, 719.6)]
const M64_TALL_EAVE := 22.4
const M64_TALL_TOP := 25.5
const M64_CREAM := Color("#e9dfc6")
const M64_PALACE := Color("#e6dfce")
const M64_STONE := Color("#cdb594")
const M64_BROWN := Color("#6a4237")
const M64_SHEET := Color("#8397a2")
const M64_BLUE := Color("#456f8c")
const M64_GRAVEL := Color("#a48f80")

const P16: PackedVector2Array = [Vector2(-161.1, 469.7), Vector2(-133.9, 458.9), Vector2(-143.8, 440.0), Vector2(-155.0, 446.6),
		Vector2(-150.9, 454.6), Vector2(-165.3, 460.3)]
const P16A: PackedVector2Array = [Vector2(-169.6, 473.3), Vector2(-161.1, 469.7), Vector2(-167.0, 455.2), Vector2(-176.2, 457.1)]
const P16_WALL := Color("#efece4")
const P16_TRIM := Color("#faf8f2")
const P16_ROOF := Color("#667984")
const P16_EAVE := 13.8
const P16_RIDGE := 17.4

const TK_SILVER := Color("#a3adb2")
const TK_RUST := Color("#735a4e")
const N2: PackedVector2Array = [Vector2(-122.9, 430.9), Vector2(-114.3, 445.8), Vector2(-112.5, 448.4), Vector2(-110.3, 449.9),
		Vector2(-107.7, 450.45), Vector2(-101.8, 450.5), Vector2(-101.4, 439.6), Vector2(-104.5, 437.5), Vector2(-107.4, 432.3),
		Vector2(-111.3, 426.8)]
const N2_WING: PackedVector2Array = [Vector2(-107.4, 432.3), Vector2(-90.5, 429.5), Vector2(-91.4, 423.4), Vector2(-111.3, 426.8)]
const N2_WALL := Color("#d9c6a0")
const N2_TRIM := Color("#e6d8ba")
const N2_STAIN := Color("#b3a384")
const N2_COURT := Color("#d6c0a4")
const N2_EAVE := 22.7
const N2_TOP := 26.6
const K6: PackedVector2Array = [Vector2(-101.8, 450.5), Vector2(-70.2, 450.2), Vector2(-71.4, 438.3), Vector2(-78.6, 438.7),
		Vector2(-83.1, 438.8), Vector2(-83.5, 437.2), Vector2(-97.0, 437.7), Vector2(-101.4, 439.6)]
const K6_WING: PackedVector2Array = [Vector2(-90.5, 429.5), Vector2(-80.1, 428.0), Vector2(-78.7, 429.1), Vector2(-78.6, 438.7),
		Vector2(-71.4, 438.3), Vector2(-72.8, 420.2), Vector2(-91.4, 423.4)]
const K6_WALL := Color("#e2cb9b")
const K6_TRIM := Color("#f0e4c0")
const K6_EAVE := 22.9
const K6_TOP := 27.5
const N4: PackedVector2Array = [Vector2(-136.6, 406.2), Vector2(-122.9, 430.9), Vector2(-112.8, 427.3), Vector2(-124.6, 402.2)]
const N4_NORTH: PackedVector2Array = [Vector2(-120.9, 410.0), Vector2(-60.8, 395.6), Vector2(-62.4, 387.7), Vector2(-124.6, 402.2)]
const N4_MID: PackedVector2Array = [Vector2(-98.5, 424.6), Vector2(-86.0, 422.5), Vector2(-88.4, 399.5), Vector2(-101.2, 402.5)]
const N4_SOUTH: PackedVector2Array = [Vector2(-112.8, 427.3), Vector2(-56.2, 417.5), Vector2(-57.4, 410.9), Vector2(-115.6, 420.9)]
const N4_WALL := Color("#d5d1ca")
const N4_STAIN := Color("#91887b")


## Each house takes its mapped outline(s); every point lies inside one.
func _find_krzyzy_houses() -> void:
	_find_tk("hoza_1", [Vector2(-120.0, 682.0)], [HOZA1])
	_find_tk("mokotowska_73", [Vector2(-118.0, 700.0)], [RUIN], ["b9090"])
	_find_tk("mokotowska_71", [Vector2(-128.0, 722.0)], [M71, M71_STREET], ["b739"])
	_find_tk("mokotowska_67", [Vector2(-134.0, 768.0)], [M67, M67_LOW], ["b774"])
	_find_tk("mokotowska_69", [M69_AT], [_circle(M69_AT, M69_R, 16)])
	_find_tk("mokotowska_64", [Vector2(-92.0, 735.0), Vector2(-90.0, 703.0), Vector2(-74.0, 722.0)], [M64_LOW, M64_TALL], ["b9130", "b9129"])
	_find_tk("plac3krzyzy_16", [Vector2(-141.0, 455.0), Vector2(-169.0, 464.0)], [P16, P16A], ["b6926"])
	_find_tk("nowy_swiat_2", [Vector2(-112.0, 442.0)], [N2, N2_WING], ["b9156"])
	_find_tk("ksiazeca_6", [Vector2(-86.0, 444.0)], [K6, K6_WING])
	_find_tk("nowy_swiat_4", [Vector2(-122.0, 415.0)], [N4, N4_NORTH, N4_MID, N4_SOUTH])


func _find_tk(key: String, anchors: Array, rings: Array, photo_fronts: Array = []) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map's own house is dropped by its vertex mean and its measured roof by the middle of
		# its box, and either can fall outside a bent outline.
		var box := Rect2(ring[0], Vector2.ZERO)
		for p in ring:
			box = box.expand(p)
		for middle: Vector2 in [_centre(ring), box.get_center()]:
			if not Geometry2D.is_point_in_polygon(middle, ring):
				zones.append(_square(middle, 0.6))
	_add_site(key, zones)
	# Balconies, awnings and eaves stand past the mapped outline.
	sites[-1]["box"] = sites[-1]["box"].grow(1.8)
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings)
	sites[-1]["pick_rings"] = picks
	if not photo_fronts.is_empty():
		sites[-1]["replaces_photo_fronts"] = photo_fronts


# --- shared by these houses only ---

## One edge of a ring as the current front, with its night profile. Returns the width.
func _tk_front(ring: PackedVector2Array, edge: int, profile := "flats_warm") -> float:
	var width := kit_front(ring[edge], ring[(edge + 1) % ring.size()])
	kit_night(profile)
	return width


## The plan itself as the current frame, so roof corners are given in world metres.
func _tk_world() -> void:
	_o = Vector2.ZERO
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	_face = 0.0


## A flat roof behind a raised kerb: the walls run up to `top`, the felt lies 0.35 m lower.
func _tk_flat_roof(ring: PackedVector2Array, top: float, wall: Color, felt: Color, edge: Color) -> void:
	_cap_at(ring, top - 0.35, felt)
	var inner := _ring_out(ring, -0.35)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var out := _out(ring, ring[i], ring[j])
		_wall(ring[i], ring[j], _g + top - 0.35, _g + top, out, wall)
		_wall(inner[j], inner[i], _g + top - 0.35, _g + top, -out, edge.darkened(0.2))
	_strip(inner, ring, _g + top, edge)


## A flat stone-material top at a height over the ground.
func _cap_at(ring: PackedVector2Array, height: float, colour: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	_cap(ring, _g + height, colour)
	_mode = keep


## One seamed roof slope between four plan points: the eave a-b at `low`, the ridge d-c at `high`.
func _tk_slope(a: Vector2, b: Vector2, c: Vector2, d: Vector2, low: float, high: float, colour: Color, spacing := 1.2) -> void:
	_tk_world()
	kit_seamed_pitch(Vector3(a.x, _g + low, a.y), Vector3(b.x, _g + low, b.y), Vector3(d.x, _g + high, d.y),
			Vector3(c.x, _g + high, c.y), colour, spacing)


## A plain wall triangle in world metres: a gable's peak, or the end of a slope.
func _tk_gable(a: Vector3, b: Vector3, c: Vector3, out: Vector2, colour: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var lift := Vector3(0.0, _g, 0.0)
	var flat := Vector2(-1, -1)
	_tri(a + lift, b + lift, c + lift, Vector3(out.x, 0.0, out.y).normalized(), colour, flat, flat, flat, -1.0)
	_mode = keep


## Vents, hatches and plant on a flat roof, in the current front's frame: [u, v, half u, half v, height].
func _tk_plant(boxes: Array, deck: float, colour: Color) -> void:
	for row: Array in boxes:
		_kbox(row[0] - row[2], row[0] + row[2], row[1] - row[3], row[1] + row[3], _g + deck - 0.1, _g + deck + row[4], colour)


# --- Hoża 1, the corner house with the bare brick back ---

func _build_hoza_1(_site: Dictionary) -> void:
	_g = _ground_under(HOZA1)
	var g := _g
	# Walls, edge by edge: brick to the south, white in the light well, plaster on the streets.
	var colours: Array[Color] = [HOZA1_BRICK, TK_WHITE.darkened(0.1), TK_WHITE.darkened(0.04), TK_WHITE.darkened(0.1), HOZA1_BRICK,
			HOZA1_WALL, HOZA1_WALL, HOZA1_WALL, Color("#b5b0a6"), Color("#b5b0a6")]
	for i in HOZA1.size():
		var j := (i + 1) % HOZA1.size()
		var street := i in [5, 6, 7]
		_wall(HOZA1[i], HOZA1[j], g - 0.8, g + (HOZA1_CORNICE if street else HOZA1_TOP), _out(HOZA1, HOZA1[i], HOZA1[j]), colours[i])
	_collide(HOZA1)
	_hoza1_roof()
	_hoza1_back()
	_hoza1_street(5, [2.4, 7.6], [2.4], 3)
	_hoza1_street(7, [1.7, 4.7, 7.9, 10.7, 13.9, 16.9, 20.1, 23.2], [7.9, 13.9, 20.1], 8)
	# The cut corner: one narrow window a floor.
	_tk_front(HOZA1, 6)
	for floor in 6:
		kit_casement(0.96, g + HOZA1_SHOP + 1.05 + HOZA1_STOREY * floor, 2.0, 0.42, TK_WHITE, TK_GLASS, Bars.TEE)


## The dark mansard on the two streets, the felt behind it, and the chimneys on the fire walls.
func _hoza1_roof() -> void:
	var g := _g
	var se := HOZA1[5]
	var ne := HOZA1[6]
	var nc := HOZA1[7]
	var nw := HOZA1[8]
	var in_se := se + Vector2(-1.3, 0.4)
	var in_ne := ne + Vector2(-1.35, 1.0)
	var in_nc := nc + Vector2(-0.75, 1.55)
	var in_nw := nw + Vector2(0.4, 1.2)
	for row: Array in [[se, ne, in_ne, in_se], [ne, nc, in_nc, in_ne], [nc, nw, in_nw, in_nc]]:
		_tk_slope(row[0], row[1], row[2], row[3], HOZA1_CORNICE, HOZA1_TOP, HOZA1_ROOF.darkened(0.25), 1.6)
	_cap_at(PackedVector2Array([HOZA1[0], HOZA1[1], HOZA1[2], HOZA1[3], HOZA1[4], in_se, in_ne, in_nc, in_nw, HOZA1[9]]),
			HOZA1_TOP, HOZA1_ROOF)
	# A low seamed pitch climbs from the streets to the fire walls.
	_tk_slope(in_se + Vector2(-0.4, -1.0), in_nc, Vector2(-120.6, 684.6), Vector2(-119.0, 688.4), HOZA1_TOP + 0.03, HOZA1_TOP + 1.7, HOZA1_ROOF)
	_tk_slope(in_nc, in_nw, Vector2(-131.4, 688.2), Vector2(-120.6, 684.6), HOZA1_TOP + 0.03, HOZA1_TOP + 1.7, HOZA1_ROOF)
	for edge: int in [5, 6, 7]:
		var width := _tk_front(HOZA1, edge)
		kit_ledge(-0.2, width + 0.2, g + HOZA1_CORNICE - 0.35, 0.4, HOZA1_WALL.lightened(0.12), 0.6)
	var north := _tk_front(HOZA1, 7)
	for k in 5:
		var u := north * (float(k) + 0.5) / 5.0
		kit_dormer(_w(u, -0.35), _b, g + HOZA1_CORNICE + 0.75, HOZA1_ROOF.darkened(0.2), TK_WHITE)


## The two bare fire walls: stepped tops, patched brick, chimneys, and the white well between them.
func _hoza1_back() -> void:
	var g := _g
	for row: Array in [[0, [[0.0, 2.6, 32.4], [2.6, 5.6, 33.8], [5.6, 8.0, 33.0]]], [4, [[0.0, 2.3, 33.2], [2.3, 6.4, 34.4], [6.4, 9.88, 32.2]]]]:
		var width := _tk_front(HOZA1, row[0])
		for step: Array in row[1]:
			_kbox(step[0], step[1], -0.5, 0.0, g + HOZA1_TOP, g + step[2], HOZA1_BRICK)
			_kbox(step[0] - 0.04, step[1] + 0.04, -0.55, 0.06, g + step[2], g + step[2] + 0.12, HOZA1_ROOF.lightened(0.2))
		# Flues stand as pale ribs, plaster hangs on in patches, a floor's old line shows.
		for u: float in [width * 0.24, width * 0.66]:
			_kquad(u - 0.45, u + 0.45, g + 13.0, g + 31.0, 0.03, HOZA1_BRICK.lightened(0.14))
		for patch: Array in [[0.06, 0.20, 21.5, 24.8], [0.34, 0.60, 25.5, 28.3], [0.36, 0.58, 17.4, 19.8], [0.78, 0.96, 19.0, 26.4], [0.76, 0.94, 29.0, 31.0]]:
			_kquad(width * patch[0], width * patch[1], g + patch[2], g + patch[3], 0.055, HOZA1_BRICK.lerp(Color("#d9bfb0"), 0.55))
		for y: float in [16.6, 20.45, 24.95, 28.55]:
			_kquad(0.1, width - 0.1, g + y, g + y + 0.12, 0.08, HOZA1_BRICK.darkened(0.2))
		kit_chimney(width * 0.3, -1.2, g + HOZA1_TOP - 0.2, 4.1, HOZA1_BRICK.darkened(0.08), 1.7, TK_WHITE.darkened(0.15))
		kit_chimney(width * 0.72, -1.1, g + HOZA1_TOP - 0.2, 3.7, TK_WHITE.darkened(0.08), 1.3, HOZA1_ROOF)
	_tk_front(HOZA1, 2)
	var sills: Array[float] = []
	for floor in 6:
		sills.append(g + HOZA1_SHOP + 1.3 + HOZA1_STOREY * floor)
	kit_casements([0.95, 2.5], sills, 1.5, 0.42, TK_WHITE, TK_GLASS, Bars.MULLION)


## One street front: shops, a smooth first floor, five floors of tall windows, some with a balcony.
func _hoza1_street(edge: int, cols: Array, balconies: Array, shops: int) -> void:
	var width := _tk_front(HOZA1, edge)
	var g := _g
	_kquad(0.0, width, g - 0.3, g + HOZA1_SHOP + HOZA1_STOREY - 0.2, 0.03, HOZA1_BASE)
	kit_ledge(0.0, width, g + HOZA1_SHOP + HOZA1_STOREY - 0.2, 0.28, HOZA1_WALL.lightened(0.15), 0.3)
	kit_ledge(0.0, width, g + HOZA1_SHOP, 0.18, HOZA1_BASE.lightened(0.12), 0.16)
	kit_ledge(0.0, width, g + HOZA1_SHOP + HOZA1_STOREY * 5.0 - 0.1, 0.2, HOZA1_WALL.lightened(0.15), 0.2)
	kit_face(0.03)
	for k in shops:
		kit_shop_pane(width * (float(k) + 0.5) / shops, g + 0.3, g + HOZA1_SHOP - 0.5, width / shops * 0.36, Color("#3a2f28"), TK_SHOP, Color("#ffd89a"))
	kit_face(0.0)
	for floor in 6:
		var y := g + HOZA1_SHOP + HOZA1_STOREY * floor
		kit_face(0.03 if floor == 0 else 0.0)
		for u: float in cols:
			var open := balconies.has(u)
			var wide := 0.95 if open or cols.size() == 2 else 0.62
			if open:
				kit_casement(u, y + 0.3, 2.75, wide, TK_WHITE, TK_GLASS, Bars.THIRDS, false)
				if floor > 0:
					kit_balcony_run(u - 1.3, u + 1.3, y + 0.2, Rail.IRON, PAL_IRON, HOZA1_BASE.darkened(0.2), 0.8)
			else:
				kit_tenement_window(u, y + 1.0, 2.05, wide, TK_WHITE, HOZA1_WALL.lightened(0.1), Head.LINTEL if floor in [1, 2] else Head.NONE, TK_GLASS)
	kit_face(0.0)


# --- Mokotowska 73, the netted ruin ---

func _build_mokotowska_73(_site: Dictionary) -> void:
	_g = _ground_under(RUIN)
	var g := _g
	_prism(RUIN, g - 0.8, g + RUIN_EAVE, RUIN_WALL, TK_CLEAR, M_STONE, M_STONE)
	_collide(RUIN)
	# Eight bays and five floors of bricked or empty openings on the street, six and five on the yard.
	for side: Array in [[1, 8], [3, 6]]:
		var width := _tk_front(RUIN, side[0])
		for floor in 5:
			for bay in int(side[1]):
				var u: float = width * (float(bay) + 0.5) / side[1]
				var y := g + 0.9 + 3.1 * floor
				var bricked := (bay * 7 + floor * 5) % 4 == 0
				_kquad(u - 0.72, u + 0.72, y - 0.12, y + 2.22, 0.03, RUIN_WALL.lightened(0.10))
				_kquad(u - 0.55, u + 0.55, y, y + 2.1, 0.055, RUIN_WALL.darkened(0.25) if bricked else RUIN_HOLE)
				if not bricked and (bay + floor) % 3 == 0:
					_kquad(u - 0.04, u + 0.04, y, y + 2.1, 0.08, Color("#8b8378"))
		for floor in 4:
			_kquad(0.0, width, g + 3.55 + 3.1 * floor, g + 3.72 + 3.1 * floor, 0.055, RUIN_WALL.lightened(0.16))
		kit_ledge(0.0, width, g + RUIN_EAVE - 0.5, 0.5, RUIN_WALL.lightened(0.08), 0.35)
	_ruin_net()
	_ruin_roof()


## The safety net on the street: sheets on poles over the cornice and the pavement, open at the
## seams and torn at a few windows, with a board fence of posters under it.
func _ruin_net() -> void:
	var g := _g
	var width := _tk_front(RUIN, 1)
	var sheets := 7
	for k in sheets:
		var u0 := width * k / sheets
		var u1 := width * (k + 1) / sheets
		for part: Vector2 in [Vector2(3.0, 6.3), Vector2(6.45, 9.5), Vector2(9.65, 12.6), Vector2(12.75, 15.5)]:
			if (k * 5 + int(part.x)) % 4 == 1:
				continue  # torn off: the brick shows
			_kquad(u0 + 0.10, u1 - 0.10, g + part.x, g + part.y, 0.42, RUIN_NET.lightened(0.04 * (k % 3)))
		_kbox(u0 - 0.05, u0 + 0.05, 0.39, 0.49, g, g + 15.7, PAL_DARK_STEEL)
	for y: float in [3.0, 9.5, 15.5]:
		_kbox(0.0, width, 0.38, 0.455, g + y, g + y + 0.10, PAL_DARK_STEEL)
	_kbox(0.2, width - 0.2, 0.6, 0.7, g - 0.4, g + 2.4, Color("#4b4a48"))
	_collide_span(PackedVector2Array([_w(0.2, 0.0), _w(0.2, 0.7), _w(width - 0.2, 0.7), _w(width - 0.2, 0.0)]), g - 0.8, g + 2.4)
	var inks: Array[Color] = [Color("#c94b3d"), Color("#e2b53b"), Color("#6d4a9a"), Color("#3f8a5b"), Color("#e8e2d4"), Color("#3a6ea8"), Color("#d77fa4")]
	for k in 20:
		var u := 0.9 + (width - 1.8) * k / 19.0
		var ink := inks[(k * 3) % inks.size()]
		_kquad(u - 0.45, u + 0.45, g + 0.7, g + 2.1, 0.73, ink)
		_kquad(u - 0.32, u + 0.32, g + 1.55, g + 1.85, 0.755, ink.lerp(Color.WHITE, 0.6))
		_kquad(u - 0.32, u + 0.20, g + 1.0, g + 1.12, 0.755, ink.darkened(0.45))


## Old tar and sheet slopes over the street wing, with two places where they have fallen in.
func _ruin_roof() -> void:
	var sw := RUIN[0]
	var se := RUIN[1]
	var ne := RUIN[2]
	var nw := RUIN[3]
	var south := sw.lerp(se, 0.46)
	var north := nw.lerp(ne, 0.42)
	var top := RUIN_EAVE + 2.9
	_tk_slope(se + Vector2(0.3, 0.0), ne + Vector2(0.3, 0.0), north, south, RUIN_EAVE, top, RUIN_ROOF, 1.1)
	_tk_slope(nw, sw, south, north, RUIN_EAVE, top, RUIN_ROOF.darkened(0.12), 1.1)
	for end: Array in [[sw, se, south, Vector2(0.3, 1.0)], [ne, nw, north, Vector2(-0.3, -1.0)]]:
		_tk_gable(Vector3(end[0].x, RUIN_EAVE, end[0].y), Vector3(end[1].x, RUIN_EAVE, end[1].y), Vector3(end[2].x, top, end[2].y), end[3], RUIN_WALL)
	# In the street front's frame the roof falls from the ridge towards v = 0.
	var width := _tk_front(RUIN, 1)
	var deep := absf(_local(south.lerp(north, 0.5)).y)
	var fall := 2.9 / deep
	_tk_world()
	_tk_front(RUIN, 1)
	for hole: Array in [[7.5, -5.2, 2.4, 2.6], [15.8, -4.0, 1.5, 1.7], [19.8, -6.2, 1.2, 1.1]]:
		kit_pitch_rooflight(Vector3(hole[0], _g + RUIN_EAVE - hole[1] * fall, hole[1]), Vector2(hole[2], hole[3]) * 1.0, Vector2(0.0, -fall),
				RUIN_ROOF.lightened(0.22), RUIN_HOLE)
		for beam in 3:
			var u: float = hole[0] - hole[2] * 0.3 + hole[2] * 0.3 * beam
			_kbox(u - 0.07, u + 0.07, hole[1] - hole[3] * 0.4, hole[1] + hole[3] * 0.4, _g + RUIN_EAVE - hole[1] * fall + 0.2,
					_g + RUIN_EAVE - hole[1] * fall + 0.34, Color("#7d6a55"))
	for patch: Array in [[3.0, -3.0, 2.6, 1.8, 0.20], [11.8, -3.2, 3.0, 2.2, 0.12], [22.0, -2.6, 2.0, 2.2, 0.18]]:
		kit_pitch_rooflight(Vector3(patch[0], _g + RUIN_EAVE - patch[1] * fall - 0.05, patch[1]), Vector2(patch[2], patch[3]), Vector2(0.0, -fall),
				RUIN_ROOF.lightened(patch[4]), RUIN_ROOF.lightened(patch[4] + 0.05))
	for u: float in [5.0, 12.4, width - 5.4]:
		kit_chimney(u, -deep + 0.6, _g + RUIN_EAVE + 2.0, 2.3, Color("#8b5a4a"), 1.1, Color("#6b6660"))


# --- Mokotowska 71 ---

func _build_mokotowska_71(_site: Dictionary) -> void:
	_g = _ground_under(M71)
	var g := _g
	_prism(M71, g - 0.8, g + M71_TOP, M71_WALL, M71_WALL.darkened(0.15), M_STONE, M_STONE)
	_prism(M71_STREET, g - 0.8, g + 22.55, M71_WALL.lightened(0.06), TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(M71_STREET, 22.9, M71_WALL.lightened(0.06), TK_FELT, TK_WHITE)
	_collide(M71)
	_collide(M71_STREET)
	var width := _tk_front(M71, 0)
	var deep := M71[1].distance_to(M71[2])
	# The glazed top floor stands back behind a terrace; the stair tower rises through it, the west end stays low.
	var upper := PackedVector2Array([_w(10.6, -1.5), _w(width, -1.5), _w(width, -deep), _w(10.6, -deep)])
	_prism(upper, g + M71_TOP, g + M71_ROOF - 0.35, M71_WALL.darkened(0.08), TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(upper, M71_ROOF, M71_WALL.lightened(0.1), TK_FELT, TK_WHITE)
	_tk_front(M71, 0)
	var stair := PackedVector2Array([_w(6.3, 0.0), _w(10.6, 0.0), _w(10.6, -deep), _w(6.3, -deep)])
	_prism(stair, g + M71_TOP, g + 26.45, M71_WALL.lightened(0.05), TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(stair, 26.8, M71_WALL.lightened(0.05), TK_FELT, TK_WHITE)
	_tk_front(M71, 0)
	var west := PackedVector2Array([_w(0.0, -1.2), _w(6.3, -1.2), _w(6.3, -deep), _w(0.0, -deep)])
	_prism(west, g + M71_TOP, g + 23.45, TK_WHITE.darkened(0.12), TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(west, 23.8, TK_WHITE.darkened(0.12), TK_FELT, TK_WHITE)
	_m71_south()
	_m71_street()
	# West end: a window and a balcony column. North: the blank painted wall over the car park.
	_tk_front(M71, 3)
	for floor in 6:
		var y := g + M71_FIRST + M71_STOREY * floor
		kit_casement(2.6, y + 0.85, 1.4, 1.0, TK_WHITE, TK_GLASS, Bars.THIRDS)
		kit_casement(6.8, y + 0.1, 2.15, 0.9, TK_WHITE, TK_GLASS, Bars.THIRDS, false)
		kit_balcony_run(5.6, 8.0, y, Rail.SOLID, M71_PANEL, M71_PANEL.darkened(0.2), 1.0)
	width = _tk_front(M71, 2)
	_kquad(0.2, width, g + 4.0, g + M71_TOP - 0.2, 0.03, Color("#cfc9c4"))


func _m71_south() -> void:
	var g := _g
	var width := _tk_front(M71, 0)
	_kquad(0.0, width, g - 0.3, g + M71_FIRST - 0.7, 0.03, Color("#4b4543"))
	kit_flat(3.8)
	for floor in 6:
		var y := g + M71_FIRST + M71_STOREY * floor
		for bay in 6:
			var u := 12.6 + 3.72 * bay
			kit_casement(u - 1.18, y + 0.85, 1.4, 0.52, TK_WHITE, TK_GLASS, Bars.MULLION)
			kit_casement(u + 0.25, y + 0.1, 2.15, 0.72, TK_WHITE, TK_GLASS, Bars.MULLION, false)
			kit_casement(u + 1.47, y + 0.85, 1.4, 0.32, TK_WHITE, TK_GLASS, Bars.NONE)
			kit_balcony_run(u - 0.65, u + 1.15, y, Rail.SOLID, M71_PANEL.lerp(Color("#9ea7a4"), 0.22 * float((bay * 3 + floor) % 3)), M71_PANEL.darkened(0.25), 1.05, M71_WALL)
		kit_casements([1.6, 4.4], [y + 0.85], 1.4, 0.72, TK_WHITE, TK_GLASS, Bars.MULLION)
		kit_casement(8.4, y + 1.6, 0.9, 0.62, TK_WHITE, TK_GLASS, Bars.MULLION, false)
	kit_casement(8.4, g + 22.7, 1.2, 0.62, TK_WHITE, TK_GLASS, Bars.MULLION, false)
	# The set-back floor's glass, the terrace kerb and its thin rail.
	kit_face(-1.5)
	kit_curtain_grid(11.0, width - 0.3, [g + M71_TOP + 0.35, g + M71_ROOF - 0.45], 14, TK_GLASS, TK_WHITE)
	kit_face(0.0)
	_kbox(10.6, width, -0.25, 0.04, g + M71_TOP, g + M71_TOP + 0.45, TK_WHITE)
	kit_railing(10.7, width - 0.1, g + M71_TOP + 0.45, g + M71_TOP + 1.05, PAL_DARK_STEEL, 1.2)
	# The roof: a row of low white vents and two hatches, as from the air.
	_tk_plant([[13.2, -4.2, 0.55, 0.45, 0.8], [15.8, -7.2, 0.7, 0.5, 0.9], [18.4, -4.6, 0.45, 0.45, 0.7], [21.0, -6.9, 0.9, 0.5, 1.0],
			[23.8, -4.3, 0.5, 0.4, 0.8], [26.6, -6.6, 0.7, 0.5, 0.9], [30.2, -4.8, 0.5, 0.5, 0.8], [31.6, -7.6, 0.8, 0.5, 0.7]], M71_ROOF - 0.35, TK_WHITE.darkened(0.05))
	_tk_plant([[17.2, -5.8, 0.6, 0.9, 0.35], [28.4, -4.4, 0.6, 0.9, 0.35]], M71_ROOF - 0.35, Color("#44494c"))


func _m71_street() -> void:
	var g := _g
	var width := _tk_front(M71_STREET, 1)
	_kquad(0.0, width, g - 0.3, g + 3.7, 0.03, Color("#b8ada0"))
	kit_face(0.03)
	kit_shop_pane(2.2, g + 0.2, g + 3.1, 1.6, PAL_DARK_STEEL, TK_SHOP, Color("#ffd89a"))
	kit_shop_pane(5.6, g + 0.2, g + 3.1, 1.3, PAL_DARK_STEEL, TK_SHOP)
	_kquad(7.5, 9.7, g, g + 2.9, 0.055, PAL_DARK_DOOR)
	kit_face(0.0)
	for floor in 6:
		kit_casements([1.5, 3.9, 6.3, 8.7], [g + 4.7 + 2.95 * floor], 1.45, 0.62, TK_WHITE, TK_GLASS, Bars.MULLION)
	# Its narrow side towards the garden is blank but for the dark base.
	width = _tk_front(M71_STREET, 0)
	_kquad(0.0, width, g - 0.3, g + 3.6, 0.03, Color("#4b4543"))


# --- Mokotowska 67, the balcony slab, and the narrow part with the painted wall ---

func _build_mokotowska_67(_site: Dictionary) -> void:
	_g = _ground_under(M67)
	var g := _g
	_prism(M67, g - 0.8, g + M67_TOP - 0.35, M67_WALL, TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(M67, M67_TOP, M67_WALL.lightened(0.1), TK_FELT.darkened(0.06), TK_WHITE)
	_prism(M67_LOW, g - 0.8, g + 20.65, M67_GREY, TK_CLEAR, M_STONE, M_STONE)
	_tk_flat_roof(M67_LOW, 21.0, M67_GREY, TK_FELT, TK_WHITE)
	_collide(M67)
	_collide(M67_LOW)
	for side: int in [1, 3]:
		_m67_balconies(side)
	# The south end: two tall strips of brown brick on the pale wall, a small window column by one.
	var width := _tk_front(M67, 0)
	_kquad(0.0, width, g + 21.0, g + M67_TOP - 0.4, 0.03, TK_WHITE.lerp(M67_WALL, 0.45))
	for u: float in [4.4, 10.6]:
		_kquad(u - 0.75, u + 0.75, g + 4.0, g + M67_TOP - 0.4, 0.055, Color("#a5745a"))
	# The north end over the garden: stair windows between blank panels.
	width = _tk_front(M67, 2)
	for floor in M67_FLOORS:
		kit_casements([3.4, width - 3.4], [g + M67_FIRST + 0.9 + M67_STOREY * floor], 1.4, 0.8, TK_WHITE, TK_GLASS, Bars.MULLION)
	# Plant and vents over the south stair, white as from the air.
	_tk_front(M67, 0)
	var deck := M67_TOP - 0.35
	_kbox(1.6, 9.8, -8.2, -1.6, g + deck - 0.1, g + 36.9, M67_WALL.lightened(0.12))
	_kbox(1.4, 10.0, -8.4, -1.4, g + 36.9, g + 37.05, TK_FELT.lightened(0.1))
	var vents: Array = []
	for k in 7:
		vents.append([4.0 + 7.0 * float(k % 2), -11.8 - 3.9 * k, 0.6, 0.5, 0.95])
		vents.append([7.6 + 1.2 * float(k % 2), -13.4 - 3.8 * k, 0.45, 0.45, 0.75])
	_tk_plant(vents, deck, TK_WHITE.darkened(0.04))
	_m67_low()


## A long side: white balcony panels from end to end on every floor under a thin brown rail, the
## flats' windows in the shade behind them, partitions between the flats.
func _m67_balconies(side: int) -> void:
	var g := _g
	var width := _tk_front(M67, side)
	var from := 7.4 if side == 1 else 0.6
	var to := width - 0.6 if side == 1 else width - 4.4
	kit_flat(6.4)
	_kquad(0.0, width, g - 0.3, g + M67_FIRST - 0.9, 0.03, Color("#8f8478"))
	var bays := int((to - from) / 3.1)
	for floor in M67_FLOORS:
		var y := g + M67_FIRST + M67_STOREY * floor
		_kquad(from, to, y - 0.1, y + M67_STOREY - 0.25, 0.03, M67_WALL.darkened(0.18))
		kit_face(0.03)
		for bay in bays:
			var u := from + (to - from) * (float(bay) + 0.5) / bays
			kit_casement(u, y + 0.75, 1.55, 1.05, TK_WHITE, TK_GLASS, Bars.THIRDS, false)
		kit_face(0.0)
		_kbox(from, to, 0.0, 1.15, y - 0.16, y, M67_WALL.darkened(0.3))
		_kbox(from, to, 1.07, 1.15, y - 0.16, y + 0.78, TK_WHITE)
		_kbox(from, to, 1.07, 1.17, y + 0.90, y + 1.04, M67_BROWN)
		for k in range(0, bays + 1, 2):
			var u := from + (to - from) * float(k) / bays
			_kbox(u - 0.05, u + 0.05, 0.0, 1.06, y, y + M67_STOREY - 0.2, M67_WALL.lightened(0.05))
	for floor in M67_FLOORS:
		var u := 3.0 if side == 1 else width - 2.2
		if side == 1 and floor < 6:
			continue
		kit_casement(u, g + M67_FIRST + 0.9 + M67_STOREY * floor, 1.4, 0.8, TK_WHITE, TK_GLASS, Bars.MULLION)


func _m67_low() -> void:
	var g := _g
	var width := _tk_front(M67_LOW, 1)
	_kquad(0.0, width, g - 0.3, g + 5.4, 0.03, TK_WHITE)
	kit_face(0.03)
	kit_shop_pane(width * 0.5, g + 0.25, g + 3.9, 1.65, Color("#2b2a29"), TK_SHOP, Color("#ffb868"))
	kit_face(0.0)
	for floor in 5:
		kit_casement(width * 0.5, g + 6.5 + 2.95 * floor, 1.45, 1.35, TK_WHITE, TK_GLASS, Bars.THIRDS)
	_m67_mural()


## The painted advert on the blind north wall: a pigeon in a green jumper photographs you back.
## The brand is a parody (warsaw-tone).
func _m67_mural() -> void:
	var g := _g
	var width := _tk_front(M67_LOW, 2)
	var mid := width * 0.5
	_kquad(0.15, width - 0.15, g + 1.2, g + 20.6, 0.03, Color("#f3f3f1"))
	_kquad(mid - 3.2, mid + 3.2, g + 1.4, g + 6.6, 0.055, Color("#1f6b4a"))
	_kquad(mid - 1.5, mid + 1.5, g + 6.6, g + 10.2, 0.055, Color("#7f8fa0"))
	for k in 4:
		var a0 := PI * k / 4.0
		var a1 := PI * (k + 1) / 4.0
		_ktri(mid, g + 12.0, mid + cos(a0) * 2.2, g + 12.0 + sin(a0) * 2.2, mid + cos(a1) * 2.2, g + 12.0 + sin(a1) * 2.2, 0.055, Color("#8b9bad"))
	_kquad(mid - 2.2, mid + 2.2, g + 10.2, g + 12.0, 0.055, Color("#8b9bad"))
	_kquad(mid + 0.9, mid + 1.7, g + 11.9, g + 12.7, 0.08, Color("#e9803a"))
	_kquad(mid + 1.15, mid + 1.45, g + 12.15, g + 12.45, 0.105, Color("#1d1d1f"))
	_kquad(mid - 1.9, mid + 0.4, g + 6.2, g + 11.4, 0.08, Color("#e0672c"))
	for lens: Vector2 in [Vector2(-1.35, 10.6), Vector2(-0.55, 10.6), Vector2(-0.95, 9.8)]:
		_kquad(mid + lens.x - 0.26, mid + lens.x + 0.26, g + lens.y - 0.26, g + lens.y + 0.26, 0.105, Color("#262628"))
	kit_face(0.03)
	kit_letters("GRUCHFON", mid, g + 17.2, 1.25, Color("#3f7fc4"), M_STONE, true)
	kit_letters("WIDZI CIĘ", mid, g + 15.6, 0.8, Color("#3a3a3c"))
	kit_face(0.0)


# --- Mokotowska 69, the round café ---

func _build_mokotowska_69(_site: Dictionary) -> void:
	var ring := kit_ccw(_circle(M69_AT, M69_R, 16))
	_g = _ground_under(ring)
	var g := _g
	_prism(ring, g - 0.8, g + 4.35, M69_WALL, TK_CLEAR, M_STONE, M_STONE)
	_collide(ring)
	_tk_flat_roof(ring, 4.7, M69_WALL.lightened(0.08), Color("#4a4d4f"), M69_WALL.lightened(0.2))
	for y: float in [1.1, 1.9, 2.7]:
		kit_ledge_ring(ring, g + y, 0.08, M69_WALL.darkened(0.12), 0.03)
	kit_ledge_ring(ring, g + 3.5, 0.22, M69_WALL.lightened(0.15), 0.16)
	# The raised ring and the kitchen's vents on the roof.
	var inner := _circle(M69_AT, 4.2, 12)
	_ring_slab(kit_ccw(inner), g + 4.3, g + 4.75, 0.28, Color("#8a5650"))
	_tk_world()
	_tk_plant([[M69_AT.x - 1.2, M69_AT.y + 0.6, 0.7, 0.5, 0.9], [M69_AT.x + 1.4, M69_AT.y - 1.0, 0.5, 0.5, 0.7]], 4.35, PAL_ALUMINIUM)
	# Windows on every other face towards the street, a red awning over the door (east).
	for i in ring.size():
		var j := (i + 1) % ring.size()
		var out := _out(ring, ring[i], ring[j])
		if out.dot(Vector2(0.85, 0.5)) < -0.2:
			continue
		var width := kit_front_out(ring[i], ring[j], out)
		kit_night("retail")
		kit_face(0.05)
		if out.x > 0.9:
			kit_shopfront(width * 0.5, g + 0.1, g + 2.6, 1.0, Color("#5b3526"), TK_SHOP, M69_WALL.lightened(0.1), Color("#b3322c"))
		elif i % 2 == 0:
			kit_shop_pane(width * 0.5, g + 0.9, g + 3.0, 0.75, Color("#5b3526"), TK_SHOP, Color("#ffc98a"))


# --- Mokotowska 64 / plac Trzech Krzyży 3 / Al. Ujazdowskie 51: the palace and the block in its yard ---

func _build_mokotowska_64(_site: Dictionary) -> void:
	_g = _ground_under(M64_LOW)
	var g := _g
	_prism(M64_LOW, g - 0.8, g + M64_EAVE, M64_PALACE, TK_CLEAR, M_STONE, M_STONE)
	_prism(M64_TALL, g - 0.8, g + M64_TALL_EAVE, M64_CREAM, TK_CLEAR, M_STONE, M_STONE)
	_collide(M64_LOW)
	_collide(M64_TALL)
	_m64_low_roof()
	_m64_tall_roof()
	_m64_palace_front(4, 7)
	_m64_palace_front(3, 17)
	_m64_palace_front(5, 5)
	_m64_street()
	_m64_gable()


## The palace's slopes: grey sheet with paired roof windows, blue glass above the break, the
## terrace cut into the south-east end.
func _m64_low_roof() -> void:
	var a := M64_LOW[0]
	var d := M64_LOW[3]
	var c := M64_LOW[4]
	var b := M64_LOW[5]
	var am := Vector2(-92.0, 715.5)
	var bm := Vector2(-91.7, 702.2)
	var cm := Vector2(-80.1, 700.4)
	var dm := Vector2(-72.7, 748.9)
	var ai := Vector2(-88.6, 715.7)
	var bi := Vector2(-88.3, 707.6)
	var ci := Vector2(-85.1, 707.1)
	var di := Vector2(-80.4, 739.0)
	var terrace := cm.lerp(dm, 0.80)
	var lap := 0.5
	var ea := a + Vector2(-lap, 0.0)
	var eb := b + Vector2(-lap, -lap)
	var ec := c + Vector2(lap * 0.8, -lap)
	var ed := d + Vector2(lap, 0.0)
	_tk_slope(ea, eb, bm, am, M64_EAVE, M64_BREAK, M64_SHEET.darkened(0.05))
	_tk_slope(eb, ec, cm, bm, M64_EAVE, M64_BREAK, M64_SHEET)
	_tk_slope(ec, ed, dm, cm, M64_EAVE, M64_BREAK, M64_SHEET.lightened(0.05))
	_tk_slope(am, bm, bi, ai, M64_BREAK, M64_INNER, M64_BLUE.darkened(0.08), 0.9)
	_tk_slope(bm, cm, ci, bi, M64_BREAK, M64_INNER, M64_BLUE, 0.9)
	_tk_slope(cm, terrace, di, ci, M64_BREAK, M64_INNER, M64_BLUE.lightened(0.08), 0.9)
	_cap_at(PackedVector2Array([ai, Vector2(-84.2, 716.0), ci, bi]), M64_INNER, M64_SHEET.darkened(0.1))
	# The west slope's end over the entrance yard, the east slope's end against the neighbour.
	_tk_gable(Vector3(a.x, M64_EAVE, a.y), Vector3(ai.x, M64_EAVE, ai.y), Vector3(am.x, M64_BREAK, am.y), Vector2(0.0, 1.0), M64_PALACE)
	_tk_gable(Vector3(ai.x, M64_EAVE, ai.y), Vector3(ai.x, M64_INNER, ai.y), Vector3(am.x, M64_BREAK, am.y), Vector2(0.0, 1.0), M64_PALACE)
	_tk_gable(Vector3(dm.x, M64_EAVE, dm.y), Vector3(d.x, M64_EAVE, d.y), Vector3(dm.x, M64_BREAK, dm.y), Vector2(0.15, 1.0), M64_CREAM)
	# The terrace: a paved deck behind a parapet, planters, the glazed wall of the block behind.
	var deck := PackedVector2Array([M64_LOW[2], dm, terrace, di])
	_prism(deck, _g + M64_EAVE, _g + 15.0, M64_CREAM, Color("#b7a992"), M_STONE, M_STONE)
	_tk_flat_roof(deck, 16.5, M64_CREAM, Color("#b7a992"), TK_WHITE)
	_tk_front(M64_LOW, 3)
	# Paired roof windows along the grey slopes, in each front's frame.
	for row: Array in [[3, 14, 3.4], [4, 0, 3.4], [5, 3, 2.9]]:
		var width := _tk_front(M64_LOW, row[0])
		var fall := (M64_BREAK - M64_EAVE) / 6.3
		for k in int(row[1]):
			var u := width * (float(k) + 0.6) / (float(row[1]) + 0.4)
			for s: float in [-0.55, 0.55]:
				kit_pitch_rooflight(Vector3(u + s, _g + M64_EAVE + row[2] * fall + 0.02, -row[2]), Vector2(0.85, 1.5), Vector2(0.0, -fall), TK_WHITE, TK_GLASS)
	var north := _tk_front(M64_LOW, 4)
	var slope := (M64_BREAK - M64_EAVE) / 6.3
	for k in 9:
		kit_pitch_rooflight(Vector3(north * 0.5 - 6.0 + 1.5 * k, _g + M64_EAVE + 3.9 * slope + 0.02, -3.9), Vector2(1.36, 1.3), Vector2(0.0, -slope), M64_SHEET.lightened(0.3), M64_BLUE)
	for edge: int in [3, 4, 5]:
		var width := _tk_front(M64_LOW, edge)
		kit_cornice(0.0, width, _g + M64_EAVE - 0.45, M64_PALACE.lightened(0.2), 0.42, 0.55)


## The block in the yard: a hipped blue-grey roof round a gravel deck with four skylights and a
## glass-topped plant room.
func _m64_tall_roof() -> void:
	var g := _g
	var ring := M64_TALL
	var top := M64_PLATEAU
	for edge: int in [1, 2, 3]:
		var j := (edge + 1) % 4
		_tk_slope(ring[edge], ring[j], top[j], top[edge], M64_TALL_EAVE, M64_TALL_TOP, [M64_SHEET, M64_SHEET.lightened(0.04), M64_SHEET.darkened(0.04), M64_SHEET.darkened(0.06)][edge])
	_cap_at(top, M64_TALL_TOP, M64_GRAVEL)
	kit_ledge_ring(top, g + M64_TALL_TOP, 0.18, M64_SHEET.lightened(0.25), 0.12)
	var south := Vector2(0.17, 1.0)
	for tri: Array in [[ring[0], top[0], top[0]], [top[1], ring[1], top[1]]]:
		_tk_gable(Vector3(tri[0].x, M64_TALL_EAVE, tri[0].y), Vector3(tri[1].x, M64_TALL_EAVE, tri[1].y), Vector3(tri[2].x, M64_TALL_TOP, tri[2].y), south, M64_CREAM)
	var width := _tk_front(ring, 0)
	var from := _local(top[0]).x
	var to := _local(top[1]).x
	_kquad(from, to, g + M64_TALL_EAVE, g + M64_TALL_TOP, 0.0, M64_CREAM)
	# On the deck, in the west front's frame: u runs from the north to the south.
	width = _tk_front(ring, 3)
	for k in 4:
		var u := 8.4 + 3.6 * k
		_kbox(u - 0.75, u + 0.75, -8.0, -6.0, g + M64_TALL_TOP - 0.05, g + M64_TALL_TOP + 0.45, TK_WHITE)
		_kquad(u - 0.6, u + 0.6, g + M64_TALL_TOP + 0.1, g + M64_TALL_TOP + 0.4, -5.97, TK_GLASS)
	_kbox(23.6, 34.6, -12.2, -3.2, g + M64_TALL_TOP - 0.05, g + M64_TALL_TOP + 1.5, M64_SHEET.lightened(0.08))
	_kbox(23.3, 34.9, -12.5, -2.9, g + M64_TALL_TOP + 1.5, g + M64_TALL_TOP + 1.68, M64_SHEET.lightened(0.22))
	_kbox(24.8, 32.4, -11.2, -4.2, g + M64_TALL_TOP + 1.6, g + M64_TALL_TOP + 1.95, Color("#38444c"))
	for k in 7:
		var u := 24.8 + 7.6 * k / 6.0
		_kbox(u - 0.09, u + 0.09, -11.2, -4.2, g + M64_TALL_TOP + 1.95, g + M64_TALL_TOP + 2.05, TK_WHITE)
	for k in 6:
		var v := -11.2 + 7.0 * k / 5.0
		_kbox(24.8, 32.4, v - 0.09, v + 0.09, g + M64_TALL_TOP + 1.98, g + M64_TALL_TOP + 2.09, TK_WHITE)
	_tk_plant([[36.0, -5.2, 0.7, 0.7, 1.1], [36.2, -10.4, 0.6, 0.8, 0.9], [21.6, -10.6, 0.5, 0.5, 0.8]], M64_TALL_TOP, PAL_ALUMINIUM)
	for side: int in [1, 3]:
		width = _tk_front(ring, side)
		var fall := (M64_TALL_TOP - M64_TALL_EAVE) / 3.7
		for k in 6:
			var u := width * (float(k) + 0.5) / 6.0
			for s: float in [-0.5, 0.5]:
				kit_pitch_rooflight(Vector3(u + s, g + M64_TALL_EAVE + 1.7 * fall + 0.02, -1.7), Vector2(0.8, 1.3), Vector2(0.0, -fall), TK_WHITE, TK_GLASS)
	# The block's upper floors over the palace roof are glass between slim posts.
	for row: Array in [[1, 2.0, 33.8, 20], [2, 0.3, 13.5, 8]]:
		_tk_front(ring, row[0], "office_rows")
		kit_curtain_grid(row[1], row[2], [g + M64_INNER + 0.3, g + M64_TALL_EAVE - 0.3], row[3], TK_GLASS.lightened(0.08), M64_CREAM.darkened(0.1))
		kit_ledge(row[1], row[2], g + M64_TALL_EAVE - 0.2, 0.22, M64_SHEET.lightened(0.2), 0.7)


## The bare south gable: cream plaster, two tall louvred strips, a dark joint at the base.
func _m64_gable() -> void:
	var g := _g
	_tk_front(M64_TALL, 0)
	for u: float in [6.6, 13.2]:
		_kquad(u - 0.95, u + 0.95, g + 15.6, g + M64_TALL_TOP - 0.3, 0.03, Color("#4a4b49"))
		for k in 13:
			_kquad(u - 0.95, u + 0.95, g + 15.8 + 0.72 * k, g + 16.05 + 0.72 * k, 0.055, Color("#a39d8f"))
		_kbox(u - 1.05, u - 0.95, 0.0, 0.12, g + 15.6, g + M64_TALL_TOP - 0.2, M64_CREAM.lightened(0.2))
		_kbox(u + 0.95, u + 1.05, 0.0, 0.12, g + 15.6, g + M64_TALL_TOP - 0.2, M64_CREAM.lightened(0.2))
	_kquad(0.0, 19.6, g + 15.2, g + 15.4, 0.03, M64_CREAM.darkened(0.2))


## One front of the palace: rusticated shops with awnings, a low mezzanine, tall hooded windows on
## the main floor, black balconies on their brackets.
func _m64_palace_front(edge: int, bays: int) -> void:
	var g := _g
	var width := _tk_front(M64_LOW, edge, "office_rows")
	var trim := M64_PALACE.lightened(0.35)
	for k in 5:
		_kquad(0.0, width, g + 0.75 + 0.78 * k, g + 0.83 + 0.78 * k, 0.03, M64_PALACE.darkened(0.16))
	kit_ledge(0.0, width, g + 4.25, 0.28, trim, 0.2)
	kit_ledge(0.0, width, g + 7.75, 0.24, trim, 0.16)
	for bay in bays:
		var u := width * (float(bay) + 0.5) / bays
		var gate := edge == 3 and bay == 5
		if gate:
			kit_face(0.03)
			kit_gateway(u, g, 2.5, 1.2, trim)
			kit_face(0.0)
		else:
			kit_face(0.03)
			kit_shop_pane(u, g + 0.25, g + 3.35, 0.92, Color("#35302c"), TK_SHOP, Color("#ffd89a"))
			kit_face(0.0)
			if bay % 2 == 0:
				_tk_awning(u, g + 3.6, 1.05, Color("#2e2d2f") if edge != 3 else Color("#e8e2d6"))
		kit_tenement_window(u, g + 5.05, 1.85, 0.56, TK_WHITE, trim, Head.NONE, TK_GLASS)
		kit_tenement_window(u, g + 8.55, 2.35, 0.60, TK_WHITE, trim, Head.GABLE if bay % 2 == 0 else Head.HOOD, TK_GLASS)
		if edge != 5 and (bay == bays / 2 or bay == 1 or bay == bays - 2):
			kit_balcony_run(u - 1.25, u + 1.25, g + 4.75, Rail.IRON, PAL_IRON, trim.darkened(0.1), 0.9)
			for s: float in [-0.95, 0.95]:
				_kbox(u + s - 0.09, u + s + 0.09, 0.0, 0.7, g + 4.2, g + 4.57, PAL_IRON)


## A small sloping canvas awning, 2 * `hw` wide, its top at y.
func _tk_awning(u: float, y: float, hw: float, canvas: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var a := _w(u - hw, 0.12)
	var b := _w(u + hw, 0.12)
	var c := _w(u + hw, 1.0)
	var d := _w(u - hw, 1.0)
	_quad(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y - 0.6, c.y), Vector3(d.x, y - 0.6, d.y),
			Vector3(_b.x * 0.5, 0.85, _b.y * 0.5), canvas)
	_mode = keep
	_kquad(u - hw, u + hw, y - 0.85, y - 0.6, 1.0, canvas.darkened(0.12))


## Mokotowska: the old white front with its brown timbered floor to the north, tall windows in warm
## stone to the south, one stone attic over both. u runs from the north to the south.
func _m64_street() -> void:
	var g := _g
	var width := _tk_front(M64_TALL, 3, "office_rows")
	var split := 22.4
	_kquad(0.0, split, g - 0.3, g + 11.0, 0.03, TK_WHITE)
	_kquad(0.0, split, g + 11.0, g + 14.1, 0.055, M64_BROWN)
	_kquad(split, width, g - 0.3, g + M64_TALL_EAVE, 0.03, M64_STONE)
	_kquad(0.0, split, g + 17.4, g + M64_TALL_EAVE, 0.03, M64_STONE)
	_kbox(0.0, split, 0.0, 0.35, g + 14.1, g + 14.35, M64_STONE.lightened(0.2))
	kit_face(0.03)
	for k in 7:
		var u := split * (float(k) + 0.5) / 7.0
		kit_shop_pane(u, g + 0.25, g + 3.4, 1.05, PAL_DARK_STEEL, TK_SHOP, Color("#ffd89a") if k % 3 != 1 else TK_CLEAR)
		kit_casements([u], [g + 4.9, g + 8.1], 1.9, 0.62, TK_WHITE, TK_GLASS, Bars.GRID)
	kit_curtain_grid(0.3, split - 0.3, [g + 14.5, g + 17.2], 13, TK_GLASS.lightened(0.1), M64_STONE)
	for k in 8:
		kit_casement(split * (float(k) + 0.5) / 8.0, g + 18.7, 2.2, 0.55, PAL_DARK_STEEL, TK_GLASS, Bars.NONE, false)
	for col in 6:
		var u := split + 1.5 + 2.45 * col
		for floor in 5:
			kit_casement(u, g + 4.9 + 3.45 * floor, 2.45, 0.66, PAL_DARK_STEEL, TK_GLASS, Bars.MULLION, false)
	for k in 5:
		_kquad(split, width, g + 4.55 + 3.45 * k, g + 4.63 + 3.45 * k, 0.055, M64_STONE.darkened(0.18))
	kit_face(0.055)
	for k in 9:
		kit_casement(split * (float(k) + 0.5) / 9.0, g + 11.8, 1.55, 0.52, TK_WHITE, TK_GLASS, Bars.GRID, false)
	for y: float in [11.25, 13.75]:
		_kquad(0.0, split, g + y, g + y + 0.12, 0.08, M64_BROWN.darkened(0.35))
	kit_face(0.0)
	# The slanted glass fence over the eaves catches the light; the glass canopy hangs over the drive.
	_kbox(0.0, width, 0.0, 0.5, g + M64_TALL_EAVE - 0.18, g + M64_TALL_EAVE + 0.06, M64_SHEET.lightened(0.2))
	for k in 14:
		var u := width * float(k) / 13.0
		var foot := _w(u, 0.45)
		var head := _w(u, 1.35)
		_beam(Vector3(foot.x, g + M64_TALL_EAVE, foot.y), Vector3(head.x, g + M64_TALL_EAVE + 1.3, head.y), 0.05, PAL_ALUMINIUM, false)
	_kbox(split + 0.3, width - 0.3, 0.03, 1.5, g + 4.05, g + 4.15, Color("#9fb7bd"))
	for k in 6:
		var u := split + 0.6 + 2.9 * k
		_kbox(u - 0.05, u + 0.05, 0.03, 1.55, g + 4.15, g + 4.27, PAL_DARK_STEEL)


# --- plac Trzech Krzyży 16 and 16A, the white corner by Nowy Świat ---

func _build_plac3krzyzy_16(_site: Dictionary) -> void:
	_g = _ground_under(P16)
	var g := _g
	kit_flood()  # lamps under the cornice wash both fronts in the evening (2026 night photo)
	_prism(P16, g - 0.8, g + P16_EAVE, P16_WALL, TK_CLEAR, M_STONE, M_STONE)
	_prism(P16A, g - 0.8, g + 15.2, P16_WALL.darkened(0.04), TK_CLEAR, M_STONE, M_STONE)
	_collide(P16)
	_collide(P16A)
	_p16_roof()
	_p16_front(0, 12, [2, 9])
	_p16_front(1, 9, [4])
	_p16_yard()
	_p16a()


## The seamed roof over the bent plan, hipped at the corner, with its roof windows and flues.
func _p16_roof() -> void:
	var sw := P16[0]
	var se := P16[1]
	var ne := P16[2]
	var nw := P16[3]
	var inner := P16[4]
	var ws := P16[5]
	var hip := Vector2(-141.2, 456.3)
	var west := sw.lerp(ws, 0.5)
	var north := ne.lerp(nw, 0.5)
	var out_s := Vector2(0.369, 0.929) * 0.6
	var out_e := Vector2(0.886, -0.464) * 0.6
	_tk_slope(sw + out_s, se + out_s + out_e, hip, west, P16_EAVE, P16_RIDGE, P16_ROOF)
	_tk_slope(se + out_s + out_e, ne + out_e, north, hip, P16_EAVE, P16_RIDGE, P16_ROOF.lightened(0.04))
	_tk_slope(inner, ws, west, hip, P16_EAVE, P16_RIDGE, P16_ROOF.darkened(0.08))
	_tk_slope(nw, inner, hip, north, P16_EAVE, P16_RIDGE, P16_ROOF.darkened(0.08))
	_tk_gable(Vector3(ne.x, P16_EAVE, ne.y), Vector3(nw.x, P16_EAVE, nw.y), Vector3(north.x, P16_RIDGE, north.y), Vector2(-0.5, -0.86), P16_WALL)
	_tk_gable(Vector3(ws.x, P16_EAVE, ws.y), Vector3(sw.x, P16_EAVE, sw.y), Vector3(west.x, P16_RIDGE, west.y), Vector2(-0.93, 0.37), P16_WALL)
	for row: Array in [[0, [4.6, 7.4, 13.8, 16.4, 19.0, 21.8], 5.15], [1, [6.0, 9.4, 14.6], 5.6]]:
		_tk_front(P16, row[0])
		var fall: float = (P16_RIDGE - P16_EAVE) / row[2]
		for u: float in row[1]:
			for s: float in [-0.5, 0.5]:
				kit_pitch_rooflight(Vector3(u + s, _g + P16_EAVE + 1.9 * fall + 0.02, -1.9), Vector2(0.85, 1.45), Vector2(0.0, -fall), TK_WHITE, TK_GLASS)
	_tk_front(P16, 0)
	for stack: Array in [[3.2, -5.9, 1.6], [10.2, -5.6, 1.2], [15.4, -6.1, 2.0], [23.4, -5.0, 1.3]]:
		kit_chimney(stack[0], stack[1], _g + P16_RIDGE - 0.6, 1.9, TK_WHITE.darkened(0.06), stack[2], PAL_ROOF_DARK)
	_tk_front(P16, 1)
	for stack: Array in [[8.2, -5.8, 1.5], [15.2, -6.0, 1.7]]:
		kit_chimney(stack[0], stack[1], _g + P16_RIDGE - 0.6, 2.0, TK_WHITE.darkened(0.06), stack[2], PAL_ROOF_DARK)
	# The kitchen's plant in the crook of the roof.
	_tk_world()
	_tk_plant([[-149.0, 456.4, 0.9, 0.7, 1.5], [-147.2, 455.2, 0.6, 0.9, 1.1]], 16.4, PAL_ALUMINIUM)


## A street front: shops in tall openings, a main floor under flat hoods with a round-headed window
## in a gable over each balcony, square windows under the cornice.
func _p16_front(edge: int, bays: int, special: Array) -> void:
	var g := _g
	var width := _tk_front(P16, edge)
	for k in 5:
		_kquad(0.0, width, g + 0.7 + 0.75 * k, g + 0.77 + 0.75 * k, 0.03, P16_WALL.darkened(0.12))
	_kquad(0.0, width, g - 0.3, g + 0.55, 0.055, PAL_GREY_GRANITE)
	kit_ledge(0.0, width, g + 4.45, 0.26, P16_TRIM, 0.2)
	kit_ledge(0.0, width, g + 9.35, 0.16, P16_TRIM, 0.10)
	kit_cornice(0.0, width, g + P16_EAVE - 0.5, P16_TRIM, 0.42, 0.62)
	for bay in bays:
		var u := width * (float(bay) + 0.5) / bays
		kit_face(0.03)
		if special.has(bay):
			kit_door(u, g + 0.2, 3.3, 0.8, P16_TRIM, PAL_OAK)
		else:
			kit_shop_pane(u, g + 0.35, g + 3.6, 0.78, Color("#4a4d50"), TK_SHOP, Color("#ffd89a") if bay % 3 != 0 else TK_CLEAR)
		kit_face(0.0)
		if special.has(bay):
			kit_tenement_window(u, g + 5.1, 2.3, 0.66, TK_WHITE, P16_TRIM, Head.ARCH, TK_GLASS)
			var rise := 1.0
			for s: float in [-1.0, 1.0]:
				_kbox(u + s * 1.12 - 0.14, u + s * 1.12 + 0.14, 0.0, 0.16, g + 4.75, g + 8.2, P16_TRIM)
			_kbox(u - 1.5, u + 1.5, 0.0, 0.26, g + 8.2, g + 8.42, P16_TRIM)
			_ktri(u - 1.5, g + 8.42, u + 1.5, g + 8.42, u, g + 8.42 + rise, 0.12, P16_TRIM)
			_ktri(u - 1.05, g + 8.52, u + 1.05, g + 8.52, u, g + 8.42 + rise - 0.2, 0.15, P16_WALL.darkened(0.14))
			kit_balcony_run(u - 1.7, u + 1.7, g + 4.9, Rail.IRON, PAL_IRON, P16_TRIM.darkened(0.12), 1.0)
		else:
			kit_tenement_window(u, g + 5.35, 2.35, 0.58, TK_WHITE, P16_TRIM, Head.HOOD, TK_GLASS)
		kit_tenement_window(u, g + 10.0, 1.7, 0.56, TK_WHITE, P16_TRIM, Head.NONE, TK_GLASS)
	if edge == 0:
		for bay: int in [10, 11]:
			_tk_awning(width * (float(bay) + 0.5) / bays, g + 3.95, 1.0, Color("#a8283a"))


func _p16_yard() -> void:
	for row: Array in [[3, 3], [4, 6]]:
		var width := _tk_front(P16, row[0])
		for bay in int(row[1]):
			var u: float = width * (float(bay) + 0.5) / row[1]
			for y: float in [1.4, 5.4, 9.8]:
				kit_casement(u, _g + y, 1.8, 0.56, TK_WHITE, TK_GLASS, Bars.TEE)


## 16A, the narrow infill: glazed bays behind two dark balconies, a long red awning over the café,
## and a roof that carries on from its neighbour's.
func _p16a() -> void:
	var g := _g
	var width := _tk_front(P16A, 0)
	var red := Color("#b32a35")
	kit_shop_band(0.3, width - 0.3, g + 0.2, g + 3.6, 1.8, TK_SHOP)
	var keep := _mode
	_mode = M_STONE
	var a := _w(0.1, 0.2)
	var b := _w(width - 0.1, 0.2)
	var c := _w(width - 0.1, 2.0)
	var d := _w(0.1, 2.0)
	_quad(Vector3(a.x, g + 4.4, a.y), Vector3(b.x, g + 4.4, b.y), Vector3(c.x, g + 3.2, c.y), Vector3(d.x, g + 3.2, d.y),
			Vector3(_b.x * 0.5, 0.85, _b.y * 0.5), red)
	_mode = keep
	_kquad(0.1, width - 0.1, g + 2.85, g + 3.2, 2.0, red.darkened(0.12))
	for y: float in [5.2, 8.6]:
		kit_curtain_grid(0.5, width - 0.5, [g + y, g + y + 2.7], 6, TK_GLASS, TK_WHITE)
		kit_balcony_run(0.4, width - 0.4, g + y, Rail.IRON, PAL_IRON, Color("#5d4a42"), 1.1, P16_WALL)
	kit_ledge(0.0, width, g + 12.1, 0.3, P16_TRIM, 0.3)
	kit_curtain_grid(0.8, width - 0.8, [g + 12.7, g + 14.6], 5, TK_GLASS, TK_WHITE)
	# One slope to the square, one to the yard.
	var west := P16A[0].lerp(P16A[3], 0.45)
	var east := P16A[1].lerp(P16A[2], 0.45)
	_tk_slope(P16A[0], P16A[1], east, west, 15.2, 17.9, P16_ROOF)
	_tk_slope(P16A[2], P16A[3], west, east, 15.2, 17.9, P16_ROOF.darkened(0.08))
	for end: Array in [[1, 2, east], [3, 0, west]]:
		var p: Vector2 = P16A[end[0]]
		var q: Vector2 = P16A[end[1]]
		var top: Vector2 = end[2]
		_tk_gable(Vector3(p.x, 15.2, p.y), Vector3(q.x, 15.2, q.y), Vector3(top.x, 17.9, top.y), _out(P16A, p, q), P16_WALL)
	_tk_front(P16A, 2)
	kit_casements([2.2, 6.6], [g + 1.6, g + 5.2, g + 8.8, g + 12.2], 1.7, 0.7, TK_WHITE, TK_GLASS, Bars.MULLION)


# --- the corner of Nowy Świat and Książęca: three houses under silver and rusty roofs ---

## An arched gable over a front's middle: the wall up to a flat curve, its moulding and its top.
func _tk_arch_gable(u: float, hw: float, y: float, rise: float, colour: Color, trim: Color) -> void:
	var steps := 8
	var keep := _mode
	for k in steps:
		var t0 := -1.0 + 2.0 * k / steps
		var t1 := -1.0 + 2.0 * (k + 1) / steps
		var a := Vector2(u + hw * t0, _g + y + rise * (1.0 - t0 * t0))
		var b := Vector2(u + hw * t1, _g + y + rise * (1.0 - t1 * t1))
		if k < steps - 1:
			_ktri(a.x, _g + y, b.x, _g + y, b.x, b.y, 0.25, colour)
		if k > 0:
			_ktri(a.x, _g + y, b.x, b.y, a.x, a.y, 0.25, colour)
		_kdiag(a.x, a.y - 0.14, b.x, b.y - 0.14, 0.14, 0.29, trim)
		_mode = M_STONE
		var p := _w(a.x, 0.38)
		var q := _w(b.x, 0.38)
		var r := _w(b.x, -1.5)
		var s := _w(a.x, -1.5)
		_quad(Vector3(p.x, a.y, p.y), Vector3(q.x, b.y, q.y), Vector3(r.x, b.y, r.y), Vector3(s.x, a.y, s.y),
				Vector3(0.0, 1.0, 0.0), TK_SILVER.darkened(0.06))
		_mode = keep


## A small mansard block or cap over a front: four seamed slopes and a flat top, in the front's frame.
func _tk_hood(u0: float, u1: float, back: float, low: float, high: float, inset: float, colour: Color) -> void:
	var a := _w(u0, 0.1)
	var b := _w(u1, 0.1)
	var c := _w(u1, -back)
	var d := _w(u0, -back)
	var e := _w(u0 + inset, -inset)
	var f := _w(u1 - inset, -inset)
	var h := _w(u1 - inset, -back + inset)
	var i := _w(u0 + inset, -back + inset)
	for row: Array in [[a, b, f, e], [b, c, h, f], [c, d, i, h], [d, a, e, i]]:
		_tk_slope(row[0], row[1], row[2], row[3], low, high, colour, 0.8)
	_cap_at(PackedVector2Array([e, f, h, i]), high, colour.lightened(0.08))


## Nowy Świat 2: shops, tall arched windows, a balcony along the middle, an arched gable with an
## oval window before a tall mansard block, and the corner turned in three facets.
func _build_nowy_swiat_2(_site: Dictionary) -> void:
	_g = _ground_under(N2)
	var g := _g
	_prism(N2, g - 0.8, g + N2_EAVE, N2_WALL, TK_CLEAR, M_STONE, M_STONE)
	_prism(N2_WING, g - 0.8, g + 24.2, N2_COURT, TK_SILVER, M_STONE, M_STONE)
	_collide(N2)
	_collide(N2_WING)
	_n2_roof()
	_n2_street()
	for edge: int in [1, 2, 3, 4]:
		_n2_corner(edge)
	_n2_court()


func _n2_roof() -> void:
	var g := _g
	var top: PackedVector2Array = [Vector2(-121.2, 430.3), Vector2(-112.9, 444.9), Vector2(-111.4, 447.1), Vector2(-109.6, 448.3),
			Vector2(-107.4, 448.75), Vector2(-101.75, 448.8), N2[6], N2[7], N2[8], N2[9]]
	for i in 5:
		_tk_slope(N2[i], N2[i + 1], top[i + 1], top[i], N2_EAVE, N2_TOP, TK_SILVER, 0.9)
	# The walls of the court and the neighbours close the roof's back.
	for i in range(5, N2.size()):
		var j := (i + 1) % N2.size()
		var from := top[5] if i == 5 else N2[i]
		var to := top[0] if j == 0 else N2[j]
		_wall(from, to, g + N2_EAVE, g + N2_TOP, _out(N2, N2[i], N2[j]), N2_COURT)
	_tk_gable(Vector3(N2[5].x, N2_EAVE, N2[5].y), Vector3(top[5].x, N2_EAVE, top[5].y), Vector3(top[5].x, N2_TOP, top[5].y), Vector2.RIGHT, N2_COURT)
	_tk_gable(Vector3(N2[0].x, N2_EAVE, N2[0].y), Vector3(top[0].x, N2_EAVE, top[0].y), Vector3(top[0].x, N2_TOP, top[0].y), Vector2(-0.33, -0.94), N2_COURT)
	_cap_at(top, N2_TOP, TK_SILVER.lightened(0.05))
	var width := _tk_front(N2, 0)
	_tk_hood(width * 0.31, width * 0.69, 5.6, N2_EAVE + 0.9, 28.9, 0.75, TK_SILVER.darkened(0.12))
	_tk_front(N2, 0)
	for stack: Array in [[2.4, -5.2, 1.5], [6.6, -8.2, 2.1], [12.8, -7.4, 1.6], [15.8, -10.4, 1.9]]:
		kit_chimney(stack[0], stack[1], g + N2_TOP - 0.1, 1.7, N2_COURT, stack[2], TK_SILVER.darkened(0.3))
	# Rust runs down the flat part from the old seams; three roof windows light the studio.
	for patch: Array in [[2.0, -7.6, 1.6, 0.5], [9.8, -9.4, 0.5, 1.7], [13.6, -11.0, 1.8, 0.4]]:
		_kbox(patch[0] - patch[2], patch[0] + patch[2], patch[1] - patch[3], patch[1] + patch[3], g + N2_TOP, g + N2_TOP + 0.05, TK_RUST.lerp(TK_SILVER, 0.35))
	_tk_front(N2, 4)
	for k in 3:
		_kbox(0.6 + 1.7 * k, 1.7 + 1.7 * k, -5.6, -3.4, g + N2_TOP - 0.05, g + N2_TOP + 0.16, TK_GLASS)


## The street front: two bays, three under the arched gable, two bays.
func _n2_street() -> void:
	var g := _g
	var width := _tk_front(N2, 0)
	var cols: Array[float] = [1.25, 3.65, 6.2, 8.6, 11.0, 13.55, 15.95]
	_n2_bands(width)
	var u0 := width * 0.285
	var u1 := width * 0.715
	_kbox(u0, u1, 0.0, 0.2, g + 9.1, g + N2_EAVE, N2_WALL.lightened(0.04))
	kit_ledge(u0 - 0.1, u1 + 0.1, g + N2_EAVE - 0.35, 0.35, N2_TRIM, 0.42)
	_tk_arch_gable(width * 0.5, 3.6, N2_EAVE, 2.1, N2_WALL.lightened(0.04), N2_TRIM)
	_tk_front(N2, 0)
	kit_face(0.25)
	kit_window(width * 0.5, g + N2_EAVE + 0.5, 0.75, Win.FRAMED, N2_TRIM, TK_GLASS, 0.6)
	for k in 5:
		if k != 2:
			kit_shop_pane(1.8 + 3.4 * k, g + 0.35, g + 4.1, 1.35, TK_SHOP.darkened(0.4), TK_SHOP, Color("#ffd89a") if k in [0, 3] else TK_CLEAR)
	kit_face(0.03)
	kit_door(8.6, g + 0.1, 3.3, 0.85, N2_WALL.darkened(0.15), PAL_OAK.darkened(0.35), true)
	for i in cols.size():
		var middle := i in [2, 3, 4]
		kit_face(0.2 if middle else 0.0)
		var y := g + 9.8
		if middle:
			kit_face(0.06)
			kit_tenement_window(cols[i], g + 5.3, 2.35, 0.85, TK_WHITE, N2_STAIN.lightened(0.1), Head.ARCH, TK_GLASS, Bars.GRID)
			kit_face(0.2)
		else:
			kit_face(0.06)
			kit_tenement_window(cols[i], g + 5.4, 2.6, 0.55, TK_WHITE, N2_STAIN.lightened(0.1), Head.SEGMENTAL, TK_GLASS)
			kit_face(0.0)
		_n2_column(cols[i], y, middle)
		if not middle:
			kit_tenement_window(cols[i], g + 20.3, 1.75, 0.5, TK_WHITE, N2_TRIM, Head.SEGMENTAL, TK_GLASS)
	kit_face(0.0)
	kit_balcony_run(u0 + 0.05, u1 - 0.05, g + 9.35, Rail.IRON, PAL_IRON, N2_STAIN, 1.25)
	for side: Vector2 in [Vector2(0.3, u0 - 0.15), Vector2(u1 + 0.15, width - 0.2)]:
		for y: float in [16.2, 19.9]:
			kit_balcony_run(side.x, side.y, g + y, Rail.IRON, PAL_IRON, N2_TRIM.darkened(0.1), 0.6)


## Three upper windows of one bay: round-headed, tall with an iron grille, segment-headed.
func _n2_column(u: float, y: float, middle := false) -> void:
	kit_tenement_window(u, y, 1.9, 0.52, TK_WHITE, N2_TRIM, Head.ARCH, TK_GLASS)
	kit_french_balcony(u, y + 3.3, 2.5, 0.52, TK_WHITE, PAL_IRON)
	kit_tenement_window(u, y + 7.0, 1.95, 0.52, TK_WHITE, N2_TRIM, Head.LINTEL if middle else Head.SEGMENTAL, TK_GLASS)


## The lines every front of the house shares: the stained lower floors, the ledges, the eave.
func _n2_bands(width: float) -> void:
	var g := _g
	_kquad(0.0, width, g - 0.3, g + 9.0, 0.03, N2_STAIN)
	for y: float in [5.2, 6.1, 7.0, 7.9]:
		_kquad(0.0, width, g + y, g + y + 0.07, 0.055, N2_STAIN.darkened(0.12))
	kit_ledge(0.0, width, g + 4.5, 0.25, N2_STAIN.lightened(0.12), 0.45)
	kit_ledge(0.0, width, g + 9.0, 0.24, N2_TRIM, 0.2)
	kit_ledge(0.0, width, g + 15.9, 0.24, N2_TRIM, 0.22)
	kit_ledge(0.0, width, g + 19.6, 0.24, N2_TRIM, 0.22)
	kit_ledge(0.0, width, g + N2_EAVE - 0.3, 0.3, TK_SILVER.darkened(0.1), 0.35)


## The three facets of the corner and the short front on Książęca, with its green roof letters.
func _n2_corner(edge: int) -> void:
	var g := _g
	var width := _tk_front(N2, edge)
	_n2_bands(width)
	var cols: Array[float] = [width * 0.5]
	if edge == 4:
		cols = [1.35, 4.25]
	elif edge == 1:
		cols.clear()  # the drainpipe's facet is plain
		_kbox(width * 0.5 - 0.07, width * 0.5 + 0.07, 0.0, 0.14, g, g + N2_EAVE, TK_SILVER.darkened(0.25))
	for u in cols:
		kit_shop_pane(u, g + 0.35, g + 4.1, 1.05, TK_SHOP.darkened(0.4), TK_SHOP, Color("#ffd89a"))
		kit_face(0.06)
		kit_tenement_window(u, g + 5.4, 2.6, 0.62, TK_WHITE, N2_STAIN.lightened(0.1), Head.ARCH, TK_GLASS)
		kit_face(0.0)
		_n2_column(u, g + 9.8)
		kit_tenement_window(u, g + 20.3, 1.75, 0.5, TK_WHITE, N2_TRIM, Head.SEGMENTAL, TK_GLASS)
	if edge != 4:
		return
	for y: float in [16.2, 19.9]:
		kit_balcony_run(0.2, width - 0.3, g + y, Rail.IRON, PAL_IRON, N2_TRIM.darkened(0.1), 0.6)
	# The watchmaker's letters on their frame at the roof's edge.
	_kbox(-1.6, width - 0.3, -0.16, -0.1, g + N2_EAVE + 0.55, g + N2_EAVE + 0.63, PAL_DARK_STEEL)
	kit_face(-0.12)  # in front of the roof's slope, down to the letters' feet
	kit_letters("SIKOR", width * 0.5 - 0.7, g + N2_EAVE + 0.7, 1.9, Color("#0f6b3c"), M_LAMP)
	kit_face(0.0)


## The yard side and the wing along the neighbour: plain plaster and small windows.
func _n2_court() -> void:
	for edge: int in [6, 7, 8]:
		var width := _tk_front(N2, edge)
		if width > 2.4:
			kit_casements([width * 0.5], _tk_floors(3.0, 3.5, 6), 1.7, 0.55, TK_WHITE, TK_GLASS, Bars.TEE)
	var span := _tk_front(N2_WING, 0)
	var cols: Array[float] = []
	for k in 5:
		cols.append(span * (float(k) + 0.5) / 5.0)
	kit_casements(cols, _tk_floors(3.0, 3.5, 6), 1.7, 0.55, TK_WHITE, TK_GLASS, Bars.TEE)


## Window sills one storey apart, absolute heights.
func _tk_floors(first: float, storey: float, count: int) -> Array[float]:
	var out: Array[float] = []
	for k in count:
		out.append(_g + first + storey * k)
	return out


## Książęca 6: a long yellow front between two bays that rise into curved silver caps, oval windows
## in the mansard and iron balconies in the middle.
func _build_ksiazeca_6(_site: Dictionary) -> void:
	_g = _ground_under(PackedVector2Array([K6[0], K6[1], Vector2(-70.5, 446.0), Vector2(-101.7, 446.0)]))
	var g := _g
	_prism(K6, g - 3.0, g + K6_EAVE, K6_WALL, TK_CLEAR, M_STONE, M_STONE)
	_prism(K6_WING, g - 3.0, g + 24.6, N2_COURT, TK_SILVER.darkened(0.04), M_STONE, M_STONE)
	_collide(K6)
	_collide(K6_WING)
	var front_l := Vector2(-101.8, 447.6)
	var front_r := Vector2(-70.45, 447.3)
	_tk_slope(K6[0], K6[1], front_r, front_l, K6_EAVE, K6_TOP, TK_SILVER, 0.9)
	var back := PackedVector2Array([front_l, front_r, K6[2], K6[3], K6[4], K6[5], K6[6], K6[7]])
	_cap_at(back, K6_TOP, TK_SILVER.lightened(0.05))
	for i in range(1, back.size()):
		var j := (i + 1) % back.size()
		_wall(back[i], back[j], g + K6_EAVE, g + K6_TOP, _out(back, back[i], back[j]), N2_COURT)
	_tk_gable(Vector3(K6[1].x, K6_EAVE, K6[1].y), Vector3(front_r.x, K6_EAVE, front_r.y), Vector3(front_r.x, K6_TOP, front_r.y), Vector2.RIGHT, N2_COURT)
	_k6_front()
	for edge: Array in [[5, 5], [2, 2]]:
		var width := _tk_front(K6, edge[0])
		var cols: Array[float] = []
		for k in int(edge[1]):
			cols.append(width * (float(k) + 0.5) / edge[1])
		kit_casements(cols, _tk_floors(2.0, 3.5, 6), 1.7, 0.55, TK_WHITE, TK_GLASS, Bars.TEE)
	var side := _tk_front(K6_WING, 3)
	kit_casements([side * 0.2, side * 0.5, side * 0.8], _tk_floors(2.0, 3.5, 6), 1.7, 0.55, TK_WHITE, TK_GLASS, Bars.TEE)


func _k6_front() -> void:
	var g := _g
	var width := _tk_front(K6, 0)
	_kquad(0.0, width, g - 0.3, g + 4.3, 0.03, N2_STAIN)
	kit_ledge(0.0, width, g + 4.3, 0.25, K6_TRIM, 0.3)
	kit_ledge(0.0, width, g + 19.2, 0.22, K6_TRIM, 0.18)
	kit_ledge(0.0, width, g + K6_EAVE - 0.35, 0.35, TK_SILVER.darkened(0.08), 0.45)
	# The two bays: half a metre proud, three narrow windows a floor, a curved gable and a cap.
	for bay: Vector2 in [Vector2(0.7, 6.3), Vector2(25.2, 30.8)]:
		_kbox(bay.x, bay.y, 0.0, 0.5, g + 4.55, g + K6_EAVE, K6_WALL.lightened(0.05))
		_tk_front(K6, 0)
		kit_face(0.5)
		var mid := (bay.x + bay.y) * 0.5
		for floor in 5:
			var y := g + 5.4 + 3.55 * floor
			for s: float in [-1.85, 0.0, 1.85]:
				var wide := 0.6 if s == 0.0 else 0.42
				kit_tenement_window(mid + s, y, 1.95, wide, TK_WHITE, K6_TRIM, Head.SEGMENTAL if s == 0.0 and floor in [0, 4] else Head.NONE, TK_GLASS)
			if floor in [1, 2, 3]:
				kit_balcony_run(mid - 1.15, mid + 1.15, y - 0.35, Rail.IRON, PAL_IRON, K6_TRIM.darkened(0.12), 0.8)
		kit_face(0.0)
		_kbox(bay.x + 0.2, bay.y - 0.2, -2.6, 0.45, g + K6_EAVE, g + K6_EAVE + 2.3, K6_WALL.lightened(0.05))
		kit_face(0.45)
		for s: float in [-1.3, 0.0, 1.3]:
			kit_tenement_window(mid + s, g + K6_EAVE + 0.4, 1.35, 0.36, TK_WHITE, K6_TRIM, Head.NONE, TK_GLASS)
		kit_ledge(bay.x + 0.1, bay.y - 0.1, g + K6_EAVE + 2.3, 0.22, K6_TRIM, 0.5)
		_k6_cap(bay.x, bay.y)
		_tk_front(K6, 0)
	# Six bays between them, the middle pair behind balconies on two floors.
	for i in 6:
		var u := 8.0 + 3.1 * i
		kit_shop_pane(u, g + 0.35, g + 3.7, 1.15, TK_SHOP.darkened(0.4), TK_SHOP, Color("#ffd89a") if i % 2 == 0 else TK_CLEAR)
		for floor in 5:
			var y := g + 5.4 + 3.55 * floor
			var open := i in [2, 3] and floor in [2, 3]
			kit_tenement_window(u, y - (0.35 if open else 0.0), 2.3 if open else 1.9, 0.55, TK_WHITE, K6_TRIM,
					Head.HOOD if floor == 1 else Head.NONE, TK_GLASS)
	for floor in [2, 3]:
		kit_balcony_run(13.1, 18.4, g + 5.0 + 3.55 * floor, Rail.IRON, PAL_IRON, K6_TRIM.darkened(0.12), 1.0)
	kit_balcony_run(6.6, 24.9, g + 19.35, Rail.IRON, PAL_IRON, K6_TRIM.darkened(0.1), 0.6)
	for bay: float in [3.5, 28.0]:
		kit_shop_pane(bay, g + 0.35, g + 3.7, 1.9, TK_SHOP.darkened(0.4), TK_SHOP, Color("#ffd89a"))
	# Five oval windows in the mansard.
	for k in 5:
		var at := _w(9.0 + 3.35 * k, -0.95)
		kit_dormer(at, _b, g + K6_EAVE + 1.2, TK_SILVER.darkened(0.1), TK_SILVER.lightened(0.15))
	_tk_front(K6, 0)
	for stack: Array in [[8.4, -5.8, 1.7], [15.8, -6.4, 2.2], [22.6, -5.6, 1.6], [29.2, -7.2, 1.5]]:
		kit_chimney(stack[0], stack[1], g + K6_TOP - 0.1, 1.8, N2_COURT, stack[2], TK_SILVER.darkened(0.3))


## The curved cap over a bay: three rows of slopes that close like a bell.
func _k6_cap(u0: float, u1: float) -> void:
	var steps := [[0.0, 25.3], [0.55, 27.1], [1.25, 28.4], [2.1, 29.0]]
	for k in steps.size() - 1:
		var i0: float = steps[k][0]
		var i1: float = steps[k + 1][0]
		var low := [Vector2(u0 + i0, 0.55 - i0), Vector2(u1 - i0, 0.55 - i0), Vector2(u1 - i0, -4.6 + i0), Vector2(u0 + i0, -4.6 + i0)]
		var high := [Vector2(u0 + i1, 0.55 - i1), Vector2(u1 - i1, 0.55 - i1), Vector2(u1 - i1, -4.6 + i1), Vector2(u0 + i1, -4.6 + i1)]
		for s in 4:
			_tk_front(K6, 0)
			var a := _w(low[s].x, low[s].y)
			var b := _w(low[(s + 1) % 4].x, low[(s + 1) % 4].y)
			var c := _w(high[(s + 1) % 4].x, high[(s + 1) % 4].y)
			var d := _w(high[s].x, high[s].y)
			_tk_slope(a, b, c, d, steps[k][1], steps[k + 1][1], TK_SILVER.lightened(0.04), 0.9)
	_tk_front(K6, 0)
	var ring := PackedVector2Array([_w(u0 + 2.1, -1.55), _w(u1 - 2.1, -1.55), _w(u1 - 2.1, -2.5), _w(u0 + 2.1, -2.5)])
	_cap_at(ring, 29.0, TK_SILVER.lightened(0.1))


## Nowy Świat 4: a pale classical front over two stained floors with an arched gate, and wings with
## rusty and silver roofs round two courts.
func _build_nowy_swiat_4(_site: Dictionary) -> void:
	_g = _ground_under(N4)
	var g := _g
	for row: Array in [[N4, 22.4, N4_WALL], [N4_NORTH, 21.4, N2_COURT.lightened(0.05)], [N4_MID, 20.8, N2_COURT], [N4_SOUTH, 20.2, N2_COURT.darkened(0.06)]]:
		_prism(row[0], g - 0.8, g + row[1], row[2], TK_CLEAR, M_STONE, M_STONE)
		_collide(row[0])
	_n4_ridge(N4, 22.4, 25.2, TK_RUST)
	_n4_ridge(N4_NORTH, 21.4, 24.6, TK_RUST.lightened(0.08))
	_n4_ridge(N4_MID, 20.8, 24.9, TK_RUST)
	_n4_ridge(N4_SOUTH, 20.2, 22.8, TK_SILVER.darkened(0.12))
	_n4_front()
	for row: Array in [[N4, 2, 5], [N4_NORTH, 0, 8], [N4_MID, 1, 4], [N4_MID, 3, 4], [N4_SOUTH, 2, 12]]:
		var width := _tk_front(row[0], row[1])
		var cols: Array[float] = []
		for k in int(row[2]):
			cols.append(width * (float(k) + 0.5) / row[2])
		kit_casements(cols, _tk_floors(1.4, 3.7, 5), 1.7, 0.55, TK_WHITE, TK_GLASS, Bars.TEE)


## A two-sided roof over a four-cornered wing, its ridge along the first edge.
func _n4_ridge(ring: PackedVector2Array, eave: float, top: float, colour: Color) -> void:
	var a := ring[0]
	var b := ring[1]
	var c := ring[2]
	var d := ring[3]
	var left := a.lerp(d, 0.5)
	var right := b.lerp(c, 0.5)
	_tk_slope(a, b, right, left, eave, top, colour, 1.0)
	_tk_slope(c, d, left, right, eave, top, colour.darkened(0.08), 1.0)
	_tk_gable(Vector3(b.x, eave, b.y), Vector3(c.x, eave, c.y), Vector3(right.x, top, right.y), _out(ring, b, c), N2_COURT)
	_tk_gable(Vector3(d.x, eave, d.y), Vector3(a.x, eave, a.y), Vector3(left.x, top, left.y), _out(ring, d, a), N2_COURT)
	_tk_front(ring, 0)
	var width := a.distance_to(b)
	var depth := a.distance_to(d) * 0.5
	for k in maxi(2, int(width / 9.0)):
		kit_chimney(width * (float(k) + 0.6) / maxi(2, int(width / 9.0)), -depth - 0.7, _g + top - 1.0, 2.2, N2_COURT.darkened(0.05), 1.3, colour.darkened(0.3))


func _n4_front() -> void:
	var g := _g
	var width := _tk_front(N4, 0)
	_kquad(0.0, width, g - 0.3, g + 9.1, 0.03, N4_STAIN)
	_kquad(0.0, width, g - 0.3, g + 3.4, 0.055, N4_WALL)
	for y: float in [4.7, 5.5, 6.3, 7.1, 7.9]:
		_kquad(0.0, width, g + y, g + y + 0.08, 0.055, N4_STAIN.darkened(0.16))
	kit_ledge(0.0, width, g + 9.1, 0.3, N4_STAIN.lightened(0.1), 0.3)
	kit_cornice(0.0, width, g + 21.7, N4_WALL.lightened(0.1), 0.6, 0.9)
	var bays := 11
	for bay in bays:
		var u := width * (float(bay) + 0.5) / bays
		var gate := bay == 5
		kit_face(0.055)
		if gate:
			kit_gateway(u, g, 3.0, 1.35, N4_STAIN.lightened(0.12))
			kit_face(0.06)
			kit_tenement_window(u, g + 5.0, 1.5, 1.05, TK_WHITE, N4_STAIN.lightened(0.12), Head.ARCH, TK_GLASS, Bars.GRID)
		else:
			kit_shop_pane(u, g + 0.35, g + 3.1, 0.8, TK_WHITE.darkened(0.2), TK_SHOP, Color("#ffd89a") if bay in [1, 8] else TK_CLEAR)
			kit_face(0.06)
			kit_tenement_window(u, g + 5.0, 2.2, 0.6, TK_WHITE, N4_STAIN.lightened(0.12), Head.LINTEL, TK_GLASS)
		kit_face(0.0)
		kit_tenement_window(u, g + 10.2, 2.1, 0.56, TK_WHITE, N4_WALL.lightened(0.12), Head.GABLE if bay in [1, 4, 6, 9] else Head.LINTEL, TK_GLASS)
		kit_tenement_window(u, g + 14.1, 1.9, 0.56, TK_WHITE, N4_WALL.lightened(0.12), Head.NONE, TK_GLASS)
		kit_tenement_window(u, g + 17.9, 1.8, 0.56, TK_WHITE, N4_WALL.lightened(0.12), Head.NONE, TK_GLASS)
	for k in 6:
		var u := width * (3.0 + float(k)) / bays
		kit_pilaster(u, g + 9.4, g + 21.6, N4_WALL.lightened(0.06), 0.55, 0.14)
	for bay: int in [1, 9]:
		var u := width * (float(bay) + 0.5) / bays
		kit_balcony_run(u - 1.4, u + 1.4, g + 9.45, Rail.IRON, PAL_IRON, N4_STAIN.darkened(0.2), 1.1)
