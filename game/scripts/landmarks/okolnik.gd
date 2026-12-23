extends "res://scripts/landmarks/shared.gd"
## The houses round Szczygla, Okólnik, Krywulta and the west end of Foksal, and Smolna 10A: the background of the
## Młotek light reel (2026-12-22). One site per address; shapes from the 3D view, fronts from street
## photos (docs/landmarks/specs/<key>.md). Rings run south-west, south-east, north-east, north-west,
## so an edge's index is its `Side`; heights are metres over the house's lowest ground.
enum Side { SOUTH, EAST, NORTH, WEST }
## What a stretch of the offices' stone base holds: nothing, low windows, or those over tall openings.
enum CityBase { BLANK, LOW, SHOP }
const OK_CLEAR := Color(0, 0, 0, 0)
const OK_GLASS := Color("#4a565f")
const OK_WHITE := Color("#eceae4")
const OK_FELT := Color("#6d7173")

const SLAB: PackedVector2Array = [Vector2(-157.5, -99.6), Vector2(-129.6, -111.0), Vector2(-133.1, -119.4), Vector2(-160.8, -107.8)]
const SLAB_WALL := Color("#cbc7be")
const SLAB_SHOP := Color("#3f8f3a")
const SLAB_STRIP := Color("#a29c92")
const SLAB_FASCIA_LOW := 3.2
const SLAB_FASCIA_TOP := 4.5
const SLAB_SILL := 5.55
const SLAB_STOREY := 2.6
const SLAB_ROWS := 9
const SLAB_LOGGIA := 28.7
const SLAB_TOP := 31.2
## How far the canopy stands out over the pavement; the FROGS sign hangs on its face.
const SLAB_CANOPY := 1.5
## Middles of the grey strips between the paired windows; on the top floor they part the loggias.
const SLAB_PAIRS: Array[float] = [5.4, 10.3, 15.15, 20.0, 24.85]
const SLAB_COLS: Array[float] = [1.55, 4.42, 6.38, 9.32, 11.28, 14.17, 16.13, 19.02, 20.98, 23.87, 25.83, 28.6]

const F10: PackedVector2Array = [Vector2(-118.1, -25.5), Vector2(-92.3, -34.8), Vector2(-98.6, -51.8), Vector2(-125.0, -42.3)]
const F10_WALL := Color("#e6dfcd")
const F10_TRIM := Color("#f3eee0")
const F10_ROOF := Color("#8f564d")
const F10_EAVE := 15.3
const F10_RISE := 4.6

const CITY: PackedVector2Array = [Vector2(-129.5, -55.4), Vector2(-124.4, -57.3), Vector2(-123.2, -52.3), Vector2(-105.5, -58.8),
		Vector2(-113.7, -80.6), Vector2(-110.5, -81.9), Vector2(-112.6, -86.5), Vector2(-114.3, -88.1), Vector2(-116.6, -87.7),
		Vector2(-138.2, -78.8)]
const CITY_PENT: PackedVector2Array = [Vector2(-119.8, -54.9), Vector2(-107.4, -59.4), Vector2(-114.5, -79.1), Vector2(-126.9, -74.6)]
const CITY_STONE := Color("#cdbfae")
const CITY_GLASS := Color("#3d4d5c")
const CITY_BLUE := Color("#34568a")
const CITY_SEDUM := Color("#76733f")
const CITY_TOP := 17.2
const CITY_PENT_TOP := 24.3

const O9_EAST: PackedVector2Array = [Vector2(-149.2, -112.9), Vector2(-133.1, -119.4), Vector2(-137.0, -128.5), Vector2(-150.2, -123.0)]
const O9_WEST: PackedVector2Array = [Vector2(-160.8, -107.8), Vector2(-149.2, -112.9), Vector2(-151.9, -119.3), Vector2(-163.7, -114.1)]
const O9_WALL := Color("#dedcd6")
const O9_ROOF := Color("#4f5f61")
const O9A: PackedVector2Array = [Vector2(-177.5, -147.5), Vector2(-149.7, -159.0), Vector2(-153.5, -168.2), Vector2(-181.2, -156.8)]
const O9A_WALL := Color("#e8e5db")
const O9A_ROOF := Color("#8a927d")

const S8: PackedVector2Array = [Vector2(-155.2, -50.4), Vector2(-146.6, -54.0), Vector2(-154.7, -72.3), Vector2(-163.4, -68.6)]
const S8_LINK: PackedVector2Array = [Vector2(-173.7, -56.5), Vector2(-160.6, -62.3), Vector2(-162.8, -67.1), Vector2(-175.6, -61.6)]
const S8_WALL := Color("#d6c9c1")

const K6: PackedVector2Array = [Vector2(-184.2, -40.0), Vector2(-170.5, -45.8), Vector2(-175.8, -61.6), Vector2(-189.0, -55.9)]
const K6_LOW: PackedVector2Array = [Vector2(-182.9, -37.2), Vector2(-169.5, -41.7), Vector2(-170.5, -45.8), Vector2(-184.2, -40.0)]
const K6_WALL := Color("#d9d0c3")
const K6_GRID := Color("#e3d3ca")
const K6_RED := Color("#cc8468")
const K6_TOP := 35.4
const K6_FIRST := 4.4
const K6_STOREY := 3.3

const S10A: PackedVector2Array = [Vector2(22.51, 35.54), Vector2(41.31, 27.74), Vector2(35.9, 14.8), Vector2(17.1, 22.6)]
## The yard wing towards Smolna 10; it ends flush in the house's own yard wall.
const S10A_WING: PackedVector2Array = [Vector2(24.6, 40.8), Vector2(30.8, 38.2), Vector2(28.72, 32.96), Vector2(22.51, 35.54)]
const S10A_WALL := Color("#dbd8d0")
const S10A_WING_WALL := Color("#cfccc5")
const S10A_DOOR := Color("#2b2a2b")
const S10A_ROOF := Color("#a9b3b9")
const S10A_EAVE := 18.2
const S10A_RISE := 3.2
const S10A_WING_EAVE := 19.7

const K8: PackedVector2Array = [Vector2(-179.2, -98.5), Vector2(-168.0, -102.6), Vector2(-188.2, -158.2), Vector2(-200.0, -155.7)]
const K8_NORTH: PackedVector2Array = [Vector2(-200.0, -155.7), Vector2(-188.2, -158.2), Vector2(-212.0, -214.5), Vector2(-220.7, -211.8)]
const K8_LINK: PackedVector2Array = [Vector2(-168.6, -103.6), Vector2(-160.7, -107.4), Vector2(-163.9, -114.7), Vector2(-171.6, -112.0)]
const K8_WALL := Color("#dfc8ab")
const K8_RED := Color("#b4534c")
const K8_LINK_RED := Color("#cf7f6c")
const K8_CREAM := Color("#e3d7bb")
const K8_ROOF := Color("#4d5054")
const K8_FIRST := 3.7
const K8_STOREY := 2.65
const K8_FLOORS := 8
const K8_TOP := 25.4


## Each house takes its mapped outline(s); the point lies inside the outline.
func _find_okolnik() -> void:
	_find_ok("szczygla_slab", [Vector2(-146.0, -109.5)], [SLAB])
	_find_ok("foksal_10", [Vector2(-108.0, -38.5)], [F10])
	_find_ok("foksal_city", [Vector2(-118.0, -70.0)], [CITY])
	_find_ok("okolnik_9", [Vector2(-141.0, -121.5)], [O9_EAST, O9_WEST])
	_find_ok("okolnik_9a", [Vector2(-165.0, -158.0)], [O9A])
	_find_ok("szczygla_8", [Vector2(-155.0, -61.0)], [S8, S8_LINK])
	_find_ok("kopernika_6", [Vector2(-180.0, -51.0)], [K6, K6_LOW])
	_find_ok("smolna_10a", [Vector2(30.0, 24.0)], [S10A, S10A_WING])
	_find_ok("kopernika_8", [Vector2(-184.0, -128.0)], [K8, K8_NORTH, K8_LINK])


func _find_ok(key: String, anchors: Array, rings: Array) -> void:
	var zones: Array = []
	for at: Vector2 in anchors:
		var ring := _tallest_at(at)
		if ring.size() < 3:
			return
		zones.append(ring)
		# The map's own house is dropped by its vertex mean, which can fall outside a bent outline.
		var centre := _centre(ring)
		if not Geometry2D.is_point_in_polygon(centre, ring):
			zones.append(_square(centre, 0.35))
	_add_site(key, zones)
	# Canopies, balconies and eaves stand past the mapped outline.
	sites[-1]["box"] = sites[-1]["box"].grow(1.6)
	var picks: Array[PackedVector2Array] = []
	picks.assign(rings)
	sites[-1]["pick_rings"] = picks


# --- shared by these houses only ---

## One side of a ring as the current front, with its night profile. Returns the width.
func _ok_front(ring: PackedVector2Array, side: int, profile := "flats_warm") -> float:
	var width := kit_front(ring[side], ring[(side + 1) % ring.size()])
	kit_night(profile)
	return width


## Home windows at every `cols` on every sill (metres over the ground), each listed for the reel.
func _ok_homes(face: String, cols: Array, sills: Array, h: float, hw: float, sashes: Array, frame: Color,
		sill := false, skip: Array = [], first_storey := 1) -> void:
	for row in sills.size():
		for col in cols.size():
			if skip.has(Vector2i(col, row)):
				continue
			kit_reel_tag(face, row + first_storey, col)
			kit_home_window(cols[col], _g + float(sills[row]), h, hw, sashes, frame, OK_GLASS, -1.0, HomeLight.AUTO, sill)


## A flat roof behind a raised kerb: the walls run up to `top`, the felt lies 0.35 m lower.
func _ok_flat_block(ring: PackedVector2Array, top: float, wall: Color, felt: Color, edge: Color) -> void:
	_prism(ring, _g - 0.8, _g + top - 0.35, wall, felt, M_STONE, M_STONE)
	_collide(ring)
	var inner := _ring_out(ring, -0.3)
	var n := ring.size()
	for i in n:
		var j := (i + 1) % n
		var out := _out(ring, ring[i], ring[j])
		_wall(ring[i], ring[j], _g + top - 0.35, _g + top, out, wall)
		_wall(inner[j], inner[i], _g + top - 0.35, _g + top, -out, edge.darkened(0.15))
	_strip(inner, ring, _g + top, edge)


## A pitched metal or tiled roof in the current front's frame, `w` along and `d` deep, eaves `eave`
## over the ground. The ridge starts `from` metres in from the left end and stops `to` short of the
## right one: 0 leaves a gable there. `lap` is the eaves' overhang on the front and the back.
func _ok_pitched(w: float, d: float, eave: float, rise: float, from: float, to: float, colour: Color,
		wall: Color, spacing := 1.7, lap := 0.45) -> void:
	var y := _g + eave
	var u0 := -lap if from > 0.0 else 0.0
	var u1 := w + lap if to > 0.0 else w
	var front_a := Vector3(u0, y, lap)
	var front_b := Vector3(u1, y, lap)
	var back_a := Vector3(u0, y, -d - lap)
	var back_b := Vector3(u1, y, -d - lap)
	var ridge_a := Vector3(from, y + rise, -d * 0.5)
	var ridge_b := Vector3(w - to, y + rise, -d * 0.5)
	kit_seamed_pitch(front_a, front_b, ridge_a, ridge_b, colour, spacing)
	kit_seamed_pitch(back_b, back_a, ridge_b, ridge_a, colour.darkened(0.06), spacing)
	for end: Array in [[from, back_a, front_a, ridge_a, -_a], [to, front_b, back_b, ridge_b, _a]]:
		if float(end[0]) > 0.0:
			kit_seamed_pitch(end[1], end[2], end[3], end[3], colour.darkened(0.03), spacing)
			continue
		var tri: Array[Vector3] = []
		for p: Vector3 in [end[1], end[2], end[3]]:
			var at := _w(p.x, p.z)
			tri.append(Vector3(at.x, p.y, at.y))
		var out: Vector2 = end[4]
		var flat := Vector2(-1, -1)
		var keep := _mode
		_mode = M_STONE
		_tri(tri[0], tri[1], tri[2], Vector3(out.x, 0.0, out.y), wall, flat, flat, flat, -1.0)
		_mode = keep


## A dressed palace window: a pale surround, the home behind it, a hood on a cornice line.
func _ok_dressed(u: float, y: float, h: float, hw: float, trim: Color, hood := true) -> void:
	_kquad(u - hw - 0.24, u + hw + 0.24, y - 0.24, y + h + 0.24, _face + 0.03, trim)
	var keep := _face
	kit_face(keep + 0.03)
	kit_home_window(u, y, h, hw, [1, 1], OK_WHITE, OK_GLASS, -1.0, HomeLight.AUTO, false)
	kit_face(keep)
	if hood:
		kit_ledge(u - hw - 0.38, u + hw + 0.38, y + h + 0.40, 0.16, trim, 0.26)


# --- Szczygla corner slab (the FROGS house) ---

func _build_szczygla_slab(_site: Dictionary) -> void:
	kit_reel_site("szczygla_slab")
	_g = _ground_under(SLAB)
	var g := _g
	_prism(SLAB, g - 0.8, g + SLAB_LOGGIA, SLAB_WALL, SLAB_STRIP, M_STONE, M_STONE)
	_collide(SLAB)
	_slab_top()
	# South, on Szczygla: twelve windows in pairs, a grey strip in each pair, white panels between floors.
	var width := _ok_front(SLAB, Side.SOUTH)
	for u: float in SLAB_COLS:
		_kquad(u - 0.70, u + 0.70, g + SLAB_FASCIA_TOP, g + SLAB_LOGGIA - 0.1, 0.03, OK_WHITE)
	for u: float in SLAB_PAIRS:
		_kquad(u - 0.24, u + 0.24, g + SLAB_FASCIA_TOP, g + SLAB_LOGGIA, 0.03, SLAB_STRIP)
	var sills: Array[float] = []
	for row in SLAB_ROWS:
		sills.append(SLAB_SILL + SLAB_STOREY * row)
	kit_face(0.03)
	_ok_homes("south", SLAB_COLS, sills, 1.42, 0.64, [1, 2], OK_WHITE)
	kit_face(0.0)
	_slab_ground(width)
	# West, on the Kopernika side: two columns with a dark strip between them.
	var west := _ok_front(SLAB, Side.WEST)
	_kquad(3.45, 4.35, g + SLAB_FASCIA_TOP, g + SLAB_TOP - 0.3, 0.03, SLAB_STRIP)
	var high := sills.duplicate()
	high.append(SLAB_SILL + SLAB_STOREY * SLAB_ROWS)
	_ok_homes("west", [2.45, 5.4], high, 1.42, 0.62, [1, 2], OK_WHITE)
	_kbox(-0.1, west, 0.0, SLAB_CANOPY, g + SLAB_FASCIA_LOW, g + SLAB_FASCIA_TOP, OK_WHITE)
	# The shop turns this corner: its green band on the canopy, glass and a second door under it.
	kit_reel_tag("shop_west", 0, 0)
	_kquad(1.6, west - 0.4, g + SLAB_FASCIA_LOW + 0.12, g + SLAB_FASCIA_TOP - 0.12, SLAB_CANOPY + 0.03, SLAB_SHOP)
	kit_face(SLAB_CANOPY + 0.03)
	kit_letters("FROGS", 4.4, g + SLAB_FASCIA_LOW + 0.33, 0.62, OK_WHITE, M_LAMP, true)
	kit_face(0.0)
	_kquad(0.0, west, g - 0.2, g + SLAB_FASCIA_LOW, 0.03, SLAB_WALL.darkened(0.2))
	kit_face(0.03)
	kit_curtain_grid(3.0, west - 0.4, [g + 0.35, g + 2.45, g + 3.1], 4, OK_GLASS.lightened(0.25), Color("#3b3f42"),
			[], pack_pane(0, 0.0, HOME_PALE), 0.10, 0.10, true)
	kit_face(0.0)
	# East, on Okólnik: a blank wall and two columns of tall French windows either side of a grey
	# band, over a glazed bay and a service door.
	_ok_front(SLAB, Side.EAST)
	_kquad(5.05, 6.15, g + 1.9, g + SLAB_TOP - 0.3, 0.03, SLAB_STRIP)
	var doors: Array[float] = []
	for row in SLAB_ROWS + 1:
		doors.append(SLAB_SILL - 0.6 + SLAB_STOREY * (row - 1))
	_ok_homes("east", [4.3, 6.95], doors, 2.05, 0.68, [1, 1, 1], OK_WHITE)
	for u: float in [4.3, 6.95]:
		for sill: float in doors:
			for rail: float in [0.16, 0.46, 0.92]:
				_kquad(u - 0.74, u + 0.74, g + sill + rail, g + sill + rail + 0.06, 0.10, PAL_IRON)
	kit_reel_tag("lobby_east", 0, 0)
	kit_curtain_grid(3.6, 5.0, [g + 0.05, g + 2.0], 2, OK_GLASS, Color("#d8d8d3"), [], pack_pane(0, 0.0, HOME_AMBER), 0.10, 0.10)
	kit_door(6.95, g + 0.05, 2.0, 0.55, OK_WHITE, Color("#8f8f8c"))
	# North: a blank wall over the neighbour's roof, three small windows near the top.
	_ok_front(SLAB, Side.NORTH)
	for spot: Vector2 in [Vector2(6.5, 28.6), Vector2(8.3, 24.6), Vector2(24.0, 26.2)]:
		kit_reel_tag("north", 9, int(spot.x))
		kit_home_window(spot.x, g + spot.y, 0.8, 0.3, [1], OK_WHITE, OK_GLASS)
	kit_reel_site("")


## The top storey stands back behind loggias parted by the grey strips; the roof slab closes over them.
func _slab_top() -> void:
	var g := _g
	var width := _ok_front(SLAB, Side.SOUTH)
	var deep := 1.35
	var back := PackedVector2Array([_w(0.0, -deep), _w(width, -deep), SLAB[2], SLAB[3]])
	_prism(back, g + SLAB_LOGGIA, g + SLAB_TOP - 0.7, SLAB_WALL.darkened(0.1), OK_CLEAR, M_STONE, M_STONE)
	_prism(SLAB, g + SLAB_TOP - 0.7, g + SLAB_TOP - 0.3, SLAB_WALL, OK_FELT, M_STONE, M_STONE)
	_soffit(SLAB, g + SLAB_TOP - 0.7, SLAB_WALL.darkened(0.35))
	kit_ledge_ring(SLAB, g + SLAB_TOP - 0.3, 0.3, OK_WHITE, 0.06)
	var inner := _ring_out(SLAB, -0.3)
	_strip(inner, SLAB, g + SLAB_TOP, OK_WHITE)
	for i in 4:
		var j := (i + 1) % 4
		_wall(inner[j], inner[i], g + SLAB_TOP - 0.3, g + SLAB_TOP, -_out(SLAB, SLAB[i], SLAB[j]), OK_WHITE.darkened(0.15))
	_kbox(0.0, width, -0.16, 0.0, g + SLAB_LOGGIA, g + SLAB_LOGGIA + 0.38, SLAB_WALL)
	for end: Vector2 in [Vector2(0.0, 0.75), Vector2(width - 0.75, width)]:
		_kbox(end.x, end.y, -deep, 0.0, g + SLAB_LOGGIA, g + SLAB_TOP - 0.7, SLAB_WALL)
	for u: float in SLAB_PAIRS:
		_kbox(u - 0.14, u + 0.14, -deep, 0.02, g + SLAB_LOGGIA, g + SLAB_TOP - 0.7, SLAB_STRIP)
	kit_face(-deep)
	for bay in 6:
		var from := 0.75 if bay == 0 else SLAB_PAIRS[bay - 1] + 0.14
		var to := width - 0.75 if bay == 5 else SLAB_PAIRS[bay] - 0.14
		kit_reel_tag("loggia", SLAB_ROWS + 1, bay)
		kit_home_window((from + to) * 0.5, g + SLAB_LOGGIA + 0.25, 1.4, (to - from) * 0.40, [1, 1, 1, 1], OK_WHITE, OK_GLASS)
	kit_face(0.0)
	for vent: Vector2 in [Vector2(3.4, -4.2), Vector2(7.6, -4.9), Vector2(11.9, -4.0), Vector2(14.0, -5.6), Vector2(20.6, -4.6),
			Vector2(24.6, -3.4), Vector2(25.4, -5.2)]:
		_kbox(vent.x - 0.55, vent.x + 0.55, vent.y - 0.35, vent.y + 0.35, g + SLAB_TOP - 0.3, g + SLAB_TOP + 0.55, OK_WHITE.darkened(0.06))


## The ground floor under the long white canopy, west to east: the shop, two entrances, a louvred
## screen, the clinic's glass. The FROGS sign itself comes from the chain table (chain_stores.json).
func _slab_ground(width: float) -> void:
	var g := _g
	var grey := Color("#8f8f8c")
	var frame := Color("#d8d8d3")
	_kbox(-SLAB_CANOPY, width + 0.25, 0.0, SLAB_CANOPY, g + SLAB_FASCIA_LOW, g + SLAB_FASCIA_TOP, OK_WHITE)
	_kquad(0.0, width, g - 0.2, g + SLAB_FASCIA_LOW, 0.03, grey)
	kit_face(0.03)
	kit_reel_tag("shop_south", 0, 0)
	kit_curtain_grid(0.4, 5.6, [g + 0.35, g + 2.45, g + 3.1], 4, OK_GLASS.lightened(0.25), Color("#3b3f42"),
			[], pack_pane(0, 0.0, HOME_PALE), 0.10, 0.10, true)
	kit_curtain_grid(5.8, 7.4, [g + 0.05, g + 2.45, g + 3.1], 2, OK_GLASS.lightened(0.25), Color("#3b3f42"),
			[], pack_pane(0, 0.0, HOME_PALE), 0.10, 0.10, true)
	# The chain's green window foil under the glass's cream line.
	_kquad(0.55, 5.45, g + 0.45, g + 1.75, 0.12, SLAB_SHOP)
	_kquad(0.55, 5.45, g + 1.75, g + 1.86, 0.12, Color("#efe6c8"))
	kit_reel_tag("lobby", 0, 1)
	for door: Vector2 in [Vector2(9.4, 11.4), Vector2(22.6, 25.0)]:
		kit_curtain_grid(door.x, door.y, [g + 0.05, g + 2.35, g + 3.1], 2, OK_GLASS, frame, [Vector2i(0, 1), Vector2i(1, 1)],
				pack_pane(0, 0.0, HOME_AMBER), 0.12, 0.12)
	kit_curtain_grid(12.4, 14.6, [g + 0.4, g + 3.1], 2, OK_GLASS, frame, [], pack_pane(0, 0.0, HOME_PALE), 0.10, 0.10)
	kit_curtain_grid(25.3, width - 0.4, [g + 0.9, g + 2.3, g + 3.1], 3, OK_GLASS, frame, [Vector2i(0, 0)],
			pack_pane(0, 0.0, HOME_PALE), 0.10, 0.10)
	_kquad(15.6, 21.8, g + 0.1, g + 3.1, 0.06, Color("#3f3a35"))
	for slat in 9:
		_kquad(15.65, 21.75, g + 0.25 + 0.32 * slat, g + 0.40 + 0.32 * slat, 0.09, Color("#6a625a"))
	kit_face(0.0)


# --- Foksal 10 ---

func _build_foksal_10(_site: Dictionary) -> void:
	kit_reel_site("foksal_10")
	_g = _ground_under(F10)
	var g := _g
	_prism(F10, g - 0.8, g + F10_EAVE, F10_WALL, OK_CLEAR, M_STONE, M_STONE)
	_collide(F10)
	kit_ledge_ring(F10, g - 0.4, 1.9, F10_WALL.darkened(0.16), 0.07)
	kit_ledge_ring(F10, g + 7.05, 0.24, F10_TRIM, 0.12)
	kit_ledge_ring(F10, g + 12.35, 0.20, F10_TRIM, 0.12)
	kit_ledge_ring(F10, g + F10_EAVE - 0.42, 0.42, F10_TRIM, 0.55)
	_f10_side(Side.SOUTH, "south", 7, 3)
	_f10_side(Side.WEST, "west", 5, -1)
	_f10_side(Side.NORTH, "north", 6, -1)
	# The door on Foksal: a stone frame, a balcony over it, steps down to the front garden.
	var width := _ok_front(F10, Side.SOUTH)
	var mid := width * 0.5
	kit_door(mid, g + 1.2, 3.3, 0.85, F10_TRIM, Color("#3d3029"))
	kit_reel_tag("lobby", 0, 0)
	_kquad(mid - 0.7, mid + 0.7, g + 3.75, g + 4.35, 0.16, OK_GLASS, pack_pane(0, 0.0, HOME_AMBER))
	kit_stair_flight(_w(mid, 2.7), _w(mid, 0.02), map.terrain_height(_w(mid, 2.7).x, _w(mid, 2.7).y), g + 1.2, 3.0, 8,
			F10_WALL.darkened(0.12), StairSide.PARAPET, StairSide.PARAPET)
	# The steps' stone sides stop a car like the wall behind them (check_colliders kind T).
	_collide_span(PackedVector2Array([_w(mid - 1.75, 0.0), _w(mid - 1.75, 2.8), _w(mid + 1.75, 2.8), _w(mid + 1.75, 0.0)]),
			g - 1.0, g + 2.1)
	# Roof: hipped on Krywulta, against the neighbour's fire wall on the east.
	width = _ok_front(F10, Side.SOUTH)
	var deep := F10[1].distance_to(F10[2])
	_ok_pitched(width, deep, F10_EAVE, F10_RISE, 8.6, 0.0, F10_ROOF, F10_WALL, 1.5, 0.55)
	var fall := F10_RISE / (deep * 0.5)
	for stack: Vector3 in [Vector3(13.4, -7.6, 3.6), Vector3(12.6, -10.4, 3.4), Vector3(21.6, -10.2, 3.2), Vector3(22.4, -6.6, 2.0), Vector3(25.2, -7.2, 2.2)]:
		var lie := g + F10_EAVE + F10_RISE - absf(-stack.y - deep * 0.5) * fall
		_kbox(stack.x - stack.z * 0.5, stack.x + stack.z * 0.5, stack.y - 0.35, stack.y + 0.35, lie - 0.5, lie + 1.5, OK_WHITE)
	for light: Vector2 in [Vector2(9.8, -6.6), Vector2(16.6, -6.4), Vector2(19.4, -5.4)]:
		kit_pitch_rooflight(Vector3(light.x, g + F10_EAVE - light.y * fall, light.y), Vector2(1.2, 1.5), Vector2(0.0, -fall), OK_WHITE, OK_GLASS)
	for u: float in [7.0, 11.5, 17.5, 22.0]:
		var foot := _w(u, -deep + 2.6)
		kit_dormer(foot, -_b, g + F10_EAVE + 2.6 * fall, F10_ROOF.darkened(0.1), OK_WHITE, OK_GLASS)
	kit_reel_site("")


## One side of the palace: cellar lights, the raised ground floor, the tall hooded first floor and
## the small attic windows. `door` is the bay the entrance takes from the ground floor (-1 none).
func _f10_side(side: int, face: String, bays: int, door: int) -> void:
	var width := _ok_front(F10, side)
	var g := _g
	for bay in bays:
		var u := width * (float(bay) + 0.5) / bays
		kit_reel_tag(face, 0, bay)
		if bay != door:
			kit_face(0.07)
			kit_home_window(u, g + 0.55, 0.65, 0.42, [1], OK_WHITE, OK_GLASS)
			kit_face(0.0)
			kit_reel_tag(face, 1, bay)
			_ok_dressed(u, g + 2.65, 2.3, 0.62, F10_TRIM, false)
			kit_ledge(u - 0.95, u + 0.95, g + 5.25, 0.22, F10_TRIM, 0.14)
		kit_reel_tag(face, 2, bay)
		_ok_dressed(u, g + 8.15, 2.6, 0.66, F10_TRIM)
		kit_ledge(u - 0.92, u + 0.92, g + 7.72, 0.17, F10_TRIM, 0.16)
		kit_reel_tag(face, 3, bay)
		_ok_dressed(u, g + 13.0, 1.15, 0.60, F10_TRIM, false)
	# Corner quoins: alternate long and short stones up both ends.
	for stone in 12:
		var long := 0.82 if stone % 2 == 0 else 0.52
		var y := g + 1.7 + stone * 0.9
		_kquad(0.0, long, y, y + 0.62, 0.05, F10_TRIM)
		if side != Side.SOUTH:
			_kquad(width - long, width, y, y + 0.62, 0.05, F10_TRIM)


# --- Foksal City, the glass and sandstone offices on Krywulta ---

func _build_foksal_city(_site: Dictionary) -> void:
	kit_reel_site("foksal_city")
	_g = _ground_under(CITY)
	var g := _g
	_ok_flat_block(CITY, CITY_TOP, CITY_STONE, CITY_SEDUM, Color("#a9adaf"))
	# Front by front: [edge, face, bays, first metre, last metre left bare, stone on each side of the
	# glass as a share of the bay, what the base holds].
	for row: Array in [[0, "south_west", 2, 0.5, 0.3, 0.16, CityBase.SHOP], [2, "south", 6, 1.2, 1.2, 0.30, CityBase.LOW],
			[3, "east", 10, 3.4, 0.8, 0.16, CityBase.LOW], [5, "tower", 2, 0.3, 0.2, 0.18, CityBase.BLANK],
			[6, "tower", 1, 0.2, 0.2, 0.18, CityBase.BLANK], [7, "tower", 1, 0.2, 0.2, 0.18, CityBase.BLANK],
			[8, "north", 8, 0.3, 5.4, 0.23, CityBase.BLANK], [8, "north_corner", 3, 19.4, 0.4, 0.27, CityBase.SHOP],
			[9, "west", 9, 0.4, 0.4, 0.16, CityBase.SHOP]]:
		_city_front(row[0], row[1], row[2], row[3], row[4], row[5], row[6])
	for edge: int in [0, 2, 3, 5, 6, 7, 8, 9]:
		_city_bands(edge)
	_city_entrance()
	# The two set-back floors: thin stone and glass strips, plant on the roof's south end.
	_prism(CITY_PENT, g + CITY_TOP - 0.4, g + CITY_PENT_TOP, CITY_GLASS.darkened(0.1), Color("#b5aca3"), M_STONE, M_STONE)
	kit_ledge_ring(CITY_PENT, g + CITY_PENT_TOP - 0.25, 0.4, Color("#a9adaf"), 0.12)
	for side in 4:
		var width := _ok_front(CITY_PENT, side, "office_rows")
		var bays := 8 if side in [Side.SOUTH, Side.NORTH] else 13
		var bay := width / bays
		for k in bays:
			kit_reel_tag(["roof_south", "roof_east", "roof_north", "roof_west"][side], 5, k)
			var mid := g + (CITY_TOP + CITY_PENT_TOP) * 0.5
			_kquad(bay * k + 0.42, bay * (k + 1) - 0.06, g + CITY_TOP + 0.35, mid - 0.12, 0.055, CITY_GLASS, _city_light(side * 20 + k, 4))
			_kquad(bay * k + 0.42, bay * (k + 1) - 0.06, mid + 0.12, g + CITY_PENT_TOP - 0.4, 0.055, CITY_GLASS, _city_light(side * 20 + k, 5))
			var low := g + CITY_TOP + (0.0 if k % 3 != 1 else 3.2)
			_kbox(bay * k - 0.06, bay * k + 0.42, 0.0, 0.16, low, g + CITY_PENT_TOP - 0.25, CITY_STONE.lightened(0.05))
	var width := _ok_front(CITY_PENT, Side.SOUTH)
	for k in 4:
		_kbox(1.6 + 2.9 * k, 3.6 + 2.9 * k, -3.1, -0.9, g + CITY_PENT_TOP, g + CITY_PENT_TOP + 0.75, Color("#c9ccca"))
	_kbox(0.3, width - 0.3, -3.8, -3.6, g + CITY_PENT_TOP, g + CITY_PENT_TOP + 0.9, Color("#a9adaf"))
	kit_reel_site("")


## An office pane by night: rooms of three bays go together, about one in six is still in at nine, in
## the warm end of the office tones. The rest keep their dark glass.
func _city_light(bay: int, storey: int) -> float:
	var room := _hash01(floorf(bay / 3.0) * 2.7 + 1.3, float(storey) * 5.1 + 0.9)
	return pack_pane(0, room, HOME_PALE) if room < 0.17 else pack_pane(1, 0.99, 0.5)


## One stretch of a front of the lower block: glass four storeys tall between flat stone piers, with a
## blue band at every floor, over the stone base.
func _city_front(edge: int, face: String, bays: int, from: float, to: float, pier: float, base: CityBase) -> void:
	var width := _ok_front(CITY, edge, "office_rows")
	var g := _g
	var bay := (width - from - to) / bays
	var low := g + 5.3
	var high := g + CITY_TOP - 0.9
	for k in bays:
		var u0 := from + bay * k + bay * pier
		var u1 := from + bay * (k + 1) - bay * pier
		kit_reel_tag(face, 0, k)
		if base != CityBase.BLANK:
			_kquad(u0, u1, g + 3.35, g + 4.75, 0.03, CITY_GLASS, _city_light(edge * 20 + k, 0))
		if base == CityBase.SHOP:
			_kquad(u0, u1, g + 0.6, g + 2.75, 0.03, CITY_GLASS.lightened(0.08), _city_light(edge * 20 + k, 9))
		for storey in 3:
			var y0 := lerpf(low, high, storey / 3.0) + 0.06
			var y1 := lerpf(low, high, (storey + 1) / 3.0) - 0.06
			kit_reel_tag(face, storey + 1, k)
			_kquad(u0, u1, y0, y1 - 0.95, 0.03, CITY_GLASS, _city_light(edge * 20 + k, storey + 1))
			_kquad(u0, u1, y1 - 0.95, y1, 0.03, CITY_BLUE)
	for k in bays + 1:
		var u := from + bay * k
		_kbox(maxf(u - bay * (pier - 0.03), 0.0), minf(u + bay * (pier - 0.03), width), 0.0, 0.30, low - 0.1, high + 0.1, CITY_STONE.lightened(0.04 if k % 2 == 0 else 0.0))


## The stone bands over the base and under the roof's edge, once along each side.
func _city_bands(edge: int) -> void:
	var width := _ok_front(CITY, edge, "office_rows")
	# Two corners of the outline turn inwards: the bands stop short there. The top one ends under the kerb.
	var stop := width - (0.36 if edge in [0, 3] else 0.0)
	kit_ledge(0.0, stop, _g + 4.85, 0.35, CITY_STONE.lightened(0.05), 0.32)
	kit_ledge(0.0, stop, _g + CITY_TOP - 0.89, 0.85, CITY_STONE.lightened(0.05), 0.32)


## The front on Szczygla under the glass: blank stone at the round corner, a lobby lit all night beside
## a red plate, three windows down to the pavement, and a second door in the dark slot by the west end.
func _city_entrance() -> void:
	_ok_front(CITY, 8, "office_rows")
	var g := _g
	kit_reel_tag("lobby", 0, 0)
	kit_curtain_grid(8.6, 12.0, [g + 0.05, g + 2.9], 4, CITY_GLASS, Color("#4a4c4e"), [], M_PAVILION + 0.5, 0.08, 0.10, true)
	_kquad(12.5, 13.2, g + 1.5, g + 2.2, 0.03, Color("#a5282d"))
	_kbox(8.3, 12.3, 0.01, 1.3, g + 2.98, g + 3.16, Color("#8d9193"))
	for k in 3:
		kit_reel_tag("north", 0, k)
		_kquad(13.6 + 1.5 * k, 14.6 + 1.5 * k, g + 0.3, g + 3.2, 0.03, CITY_GLASS, _city_light(180 + k, 9))
	kit_reel_tag("slot", 0, 0)
	_kquad(18.25, 19.35, g + 5.3, g + CITY_TOP - 0.9, 0.03, CITY_GLASS.darkened(0.35))
	kit_curtain_grid(18.2, 19.4, [g + 0.05, g + 2.6], 2, CITY_GLASS, Color("#4a4c4e"), [], pack_pane(0, 0.0, HOME_PALE), 0.08, 0.10)
	_kbox(18.0, 19.5, 0.01, 0.9, g + 2.75, g + 2.9, Color("#8d9193"))


# --- Okólnik 9 and 9A, the white houses either side of the Krasiński Library ---

func _build_okolnik_9(_site: Dictionary) -> void:
	kit_reel_site("okolnik_9")
	_g = minf(_ground_under(O9_EAST), _ground_under(O9_WEST))
	var g := _g
	for ring: PackedVector2Array in [O9_EAST, O9_WEST]:
		_prism(ring, g - 0.8, g + 20.4, O9_WALL, OK_CLEAR, M_STONE, M_STONE)
		_collide(ring)
	# On Okólnik: two pairs of windows a floor, small iron balconies, a cornice under the attic storey.
	var width := _ok_front(O9_EAST, Side.EAST)
	kit_ledge(0.0, width, g - 0.4, 1.5, O9_WALL.darkened(0.12), 0.08)
	kit_ledge(0.0, width, g + 4.7, 0.25, OK_WHITE, 0.16)
	kit_ledge(-0.3, width + 0.3, g + 16.5, 0.45, OK_WHITE, 0.65)
	kit_ledge(-0.2, width + 0.2, g + 20.0, 0.4, OK_WHITE, 0.5)
	var cols := [1.75, 3.5, 6.4, 8.15]
	_ok_homes("east", cols, [1.9, 6.2, 9.8, 13.2], 2.1, 0.52, [1, 1], OK_WHITE, true)
	_ok_homes("east", cols, [17.7], 1.3, 0.46, [1, 1], OK_WHITE, true, [], 5)
	for spot: Vector2 in [Vector2(2.62, 9.5), Vector2(7.28, 9.5), Vector2(2.62, 12.9), Vector2(7.28, 12.9)]:
		kit_balcony_run(spot.x - 1.6, spot.x + 1.6, g + spot.y, Rail.IRON, PAL_IRON, OK_WHITE, 0.55, O9_WALL)
	kit_balcony_run(2.2, 7.7, g + 5.9, Rail.SOLID, OK_WHITE, OK_WHITE.darkened(0.08), 1.1, O9_WALL)
	for u: float in [2.62, 7.28]:
		_kquad(u - 0.32, u + 0.32, g + 15.6, g + 16.2, 0.05, OK_WHITE)
	# Courtyard side: paired and single windows, and a stair tower with a round light at the west end.
	width = _ok_front(O9_WEST, Side.NORTH)
	_ok_homes("court", [2.6, 5.4, 8.4, 9.9], [1.9, 5.8, 9.6, 13.3, 17.1], 1.9, 0.50, [1, 1], OK_WHITE)
	kit_ledge(0.0, width, g + 20.0, 0.4, OK_WHITE, 0.4)
	width = _ok_front(O9_EAST, Side.NORTH)
	kit_ledge(0.0, width, g + 20.0, 0.4, OK_WHITE, 0.4)
	_ok_homes("court", [10.6, 12.6], [5.8, 9.6, 13.3, 17.1], 1.7, 0.45, [1, 1], OK_WHITE, false, [], 2)
	width = _ok_front(O9_WEST, Side.NORTH)
	_kbox(width - 2.6, width + 0.2, -3.4, 0.55, g - 0.8, g + 22.4, O9_WALL)
	kit_face(0.55)
	_ok_homes("stair", [width - 1.2], [3.6, 7.4, 11.2, 15.0, 18.4], 1.7, 0.45, [1, 1], OK_WHITE)
	kit_face(0.0)
	_hip(width - 1.2, -1.5, 1.7, 2.2, g + 22.4, 1.5, O9_ROOF)
	# One low metal roof falls from the slab's wall to the courtyard, hipped to the street.
	_lean_to(O9_EAST, 20.4, 2.9, 2.4, O9_ROOF, O9_WALL)
	_lean_to(O9_WEST, 20.4, 2.9, 0.0, O9_ROOF, O9_WALL)
	_ok_front(O9_EAST, Side.SOUTH)
	for spot: Vector2 in [Vector2(3.0, -4.6), Vector2(8.0, -5.2)]:
		_kbox(spot.x - 0.5, spot.x + 0.5, spot.y - 0.35, spot.y + 0.35, g + 21.0, g + 23.3, OK_WHITE)
	kit_reel_site("")


## A lean-to roof over a wing: high along the ring's first edge, low on the opposite one, `hip` metres
## of slope at the right end (0: none). `wall_up` closes the high side where no neighbour stands.
func _lean_to(ring: PackedVector2Array, eave: float, rise: float, hip: float, roof: Color, wall: Color, wall_up := false) -> void:
	var width := _ok_front(ring, Side.SOUTH)
	var y := _g + eave
	var deep := ring[1].distance_to(ring[2])
	var lap := 0.4
	var low_a := Vector3(0.0, y, -deep - lap)
	var low_b := Vector3(width + (lap if hip > 0.0 else 0.0), y, -deep - lap)
	var high_a := Vector3(0.0, y + rise, 0.0)
	var high_b := Vector3(width - hip, y + rise, 0.0)
	kit_seamed_pitch(low_a, low_b, high_a, high_b, roof, 1.8)
	if hip > 0.0:
		kit_seamed_pitch(low_b, Vector3(width + lap, y, 0.0), high_b, high_b, roof.lightened(0.04), 1.8)
	# The first end is a wall: where wings step, it shows over the other roof.
	_ktri_side(0.0, y, deep, rise, wall)
	if wall_up:
		_kquad(0.0, width - hip, y, y + rise, 0.0, wall)
		var a := _w(width - hip, 0.0)
		var b := _w(width, 0.0)
		var flat := Vector2(-1, -1)
		var keep := _mode
		_mode = M_STONE
		_tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y + rise, a.y), Vector3(_b.x, 0.0, _b.y), wall, flat, flat, flat, -1.0)
		_mode = keep


## The triangle that closes a lean-to roof's end at u, facing back along the front.
func _ktri_side(u: float, y: float, deep: float, rise: float, colour: Color) -> void:
	var a := _w(u, 0.0)
	var b := _w(u, -deep)
	var flat := Vector2(-1, -1)
	var keep := _mode
	_mode = M_STONE
	_tri(Vector3(a.x, y, a.y), Vector3(a.x, y + rise, a.y), Vector3(b.x, y, b.y), Vector3(-_a.x, 0.0, -_a.y), colour, flat, flat, flat, -1.0)
	_mode = keep


func _build_okolnik_9a(_site: Dictionary) -> void:
	kit_reel_site("okolnik_9a")
	_g = _ground_under(O9A)
	var g := _g
	_prism(O9A, g - 0.8, g + 22.0, O9A_WALL, OK_CLEAR, M_STONE, M_STONE)
	_collide(O9A)
	kit_ledge_ring(O9A, g - 0.4, 1.6, O9A_WALL.darkened(0.14), 0.08)
	kit_ledge_ring(O9A, g + 17.0, 0.35, OK_WHITE, 0.45)
	kit_ledge_ring(O9A, g + 21.5, 0.5, OK_WHITE, 0.55)
	var sills := [2.1, 5.9, 9.8, 13.7, 18.0]
	# On Okólnik: two pairs a floor and a long stone balcony over the ground floor.
	_ok_front(O9A, Side.EAST)
	_ok_homes("east", [2.1, 3.7, 6.3, 7.9], sills.slice(0, 4), 2.05, 0.55, [1, 1], OK_WHITE, true)
	_ok_homes("east", [2.1, 3.7, 6.3, 7.9], [18.5], 1.3, 0.50, [1, 1], OK_WHITE, true, [], 5)
	for u: float in [2.9, 7.1]:
		for sill: float in [9.8, 13.7]:
			for rail: float in [0.12, 0.42, 0.85]:
				_kquad(u - 1.5, u + 1.5, g + sill + rail, g + sill + rail + 0.06, 0.22, PAL_IRON)
	kit_balcony_run(1.0, 9.0, g + 5.5, Rail.SOLID, OK_WHITE, OK_WHITE.darkened(0.1), 1.0, O9A_WALL)
	# Towards the library: single and paired windows and a shallow round bay under a little roof.
	_ok_front(O9A, Side.SOUTH)
	_ok_homes("south", [2.6, 6.1, 7.9, 11.4, 18.1, 21.2], sills, 2.05, 0.60, [1, 1], OK_WHITE, true)
	var bow := PackedVector2Array([_w(13.6, -0.1), _w(14.2, 0.75), _w(16.4, 0.75), _w(17.0, -0.1)])
	_prism(bow, g - 0.8, g + 20.6, O9A_WALL, OK_CLEAR, M_STONE, M_STONE)
	_frustum(_ring_out(bow, 0.15), g + 20.6, _ring_out(bow, -0.35), g + 21.4, O9A_ROOF, O9A_ROOF)
	kit_face(0.75)
	_ok_homes("stair", [15.3], [3.9, 7.8, 11.7, 15.6, 18.0], 1.7, 0.42, [1, 1], OK_WHITE, false, [Vector2i(0, 4)])
	kit_face(0.0)
	# The yard side, seen from Ordynacka's back gardens.
	_ok_front(O9A, Side.NORTH)
	_ok_homes("north", [6.8, 9.4, 11.6, 16.2, 19.2, 26.0], sills, 1.95, 0.55, [1, 1], OK_WHITE)
	_ok_front(O9A, Side.WEST)
	_ok_homes("west", [2.2], [15.2, 18.6], 1.2, 0.35, [1], OK_WHITE)
	var width := _ok_front(O9A, Side.SOUTH)
	_ok_pitched(width, 9.95, 22.0, 3.1, 0.0, 5.0, O9A_ROOF, O9A_WALL, 1.6, 0.6)
	for stack: Vector2 in [Vector2(11.8, -3.6), Vector2(14.4, -3.4), Vector2(23.0, -2.6), Vector2(8.0, -7.4), Vector2(13.6, -7.8), Vector2(18.4, -7.0)]:
		_kbox(stack.x - 0.35, stack.x + 0.35, stack.y - 0.5, stack.y + 0.5, g + 23.0, g + 25.3, OK_WHITE.darkened(0.08))
	kit_reel_site("")


# --- Szczygla 8 ---

func _build_szczygla_8(_site: Dictionary) -> void:
	kit_reel_site("szczygla_8")
	_g = _ground_under(S8)
	var g := _g
	_ok_flat_block(S8, 13.5, S8_WALL, OK_FELT.lightened(0.08), OK_WHITE)
	_ok_flat_block(S8_LINK, 7.8, S8_WALL, OK_FELT, OK_WHITE)
	kit_ledge_ring(S8, g - 0.4, 1.35, Color("#5d4a42"), 0.05)
	# On Krywulta: eight bays, French doors with a small dark balcony stepping across the windows.
	var width := _ok_front(S8, Side.EAST)
	var sills := [1.75, 4.75, 7.75, 10.7]
	for bay in 8:
		var u := 1.7 + (width - 3.4) * bay / 7.0
		for row in 4:
			if row == 0 and bay == 3:
				continue  # the street door
			kit_reel_tag("east", row, bay)
			if row > 0 and (bay + 2 * row) % 4 == 1:
				var deck := g + float(sills[row]) - 0.85
				kit_home_window(u, deck + 0.05, 2.25, 0.60, [1, 1], OK_WHITE, OK_GLASS)
				kit_balcony_run(u - 0.95, u + 0.95, deck, Rail.IRON, PAL_IRON, S8_WALL.darkened(0.25), 0.8, S8_WALL)
			else:
				kit_home_window(u, g + float(sills[row]), 1.4, 0.62, [1, 1], OK_WHITE, OK_GLASS, -1.0, HomeLight.AUTO, true)
	kit_door(1.7 + (width - 3.4) * 3.0 / 7.0, g + 0.1, 2.2, 0.55, OK_WHITE, Color("#4b3a31"))
	_ok_front(S8, Side.NORTH)
	_ok_homes("north", [7.6], [1.75, 4.75, 7.75, 10.7], 1.4, 0.55, [1, 1], OK_WHITE)
	_ok_front(S8, Side.SOUTH)
	_ok_homes("south", [4.2], [6.4, 9.4], 0.8, 0.32, [1], OK_WHITE)
	_ok_front(S8, Side.WEST)
	_ok_homes("west", [12.0, 14.6, 17.4], [1.75, 4.75, 7.75, 10.7], 1.4, 0.62, [1, 1], OK_WHITE)
	# The two-storey link towards Kopernika: four windows over a glazed door and three display windows.
	width = _ok_front(S8_LINK, Side.NORTH, "retail_podium")
	kit_ledge(0.0, width, g - 0.4, 0.85, Color("#5d4a42"), 0.05)
	_ok_homes("link", [2.0, 5.1, 8.3, 11.5], [5.0], 1.45, 0.62, [1, 1], OK_WHITE)
	kit_reel_tag("shop_north", 0, 0)
	kit_face(0.06)
	kit_curtain_grid(1.1, 2.9, [g + 0.1, g + 2.3, g + 2.8], 2, OK_GLASS, Color("#5b4636"), [], pack_pane(0, 0.0, HOME_AMBER), 0.10, 0.10)
	kit_face(0.0)
	for u: float in [5.1, 8.3, 11.5]:
		kit_curtain_grid(u - 1.0, u + 1.0, [g + 0.65, g + 2.8], 1, OK_GLASS, OK_WHITE.darkened(0.2), [Vector2i(0, 0)],
				pack_pane(0, 0.0, HOME_PALE), 0.08, 0.10)
	kit_face(0.14)
	kit_reel_tag("sign", 0, 0)
	kit_letters("LODÓWKI", 11.5, g + 2.25, 0.30, Color("#e8e6df"), M_LAMP, false)
	kit_face(0.0)
	width = _ok_front(S8, Side.SOUTH)
	for vent: Vector3 in [Vector3(4.2, -5.0, 1.0), Vector3(3.2, -10.2, 0.8), Vector3(6.2, -15.6, 0.7), Vector3(5.2, -1.6, 0.6)]:
		_kbox(vent.x - vent.z, vent.x + vent.z, vent.y - 0.5, vent.y + 0.5, g + 13.1, g + 14.2, OK_WHITE.darkened(0.12))
	kit_reel_site("")


# --- Kopernika 6 ---

func _build_kopernika_6(_site: Dictionary) -> void:
	kit_reel_site("kopernika_6")
	_g = _ground_under(K6)
	var g := _g
	_ok_flat_block(K6, K6_TOP, K6_WALL, OK_FELT, OK_WHITE)
	_ok_flat_block(K6_LOW, 22.0, K6_GRID.darkened(0.06), OK_FELT, OK_WHITE.darkened(0.1))
	_k6_grid(Side.EAST, "east", [0, 1, 2, 1, 0], 9)
	_k6_grid(Side.WEST, "west", [0, 1, 1, 1, 0], 8)
	# The shops on Kopernika, and the lower strip's windows beside the tower.
	var street := _ok_front(K6, Side.WEST)
	kit_reel_tag("shop_west", 0, 0)
	kit_curtain_grid(0.5, street - 0.5, [g + 0.4, g + 3.2], 8, OK_GLASS, Color("#56585a"), [Vector2i(2, 0), Vector2i(3, 0), Vector2i(6, 0)],
			pack_pane(0, 0.0, HOME_PALE), 0.10, 0.12)
	kit_ledge(0.2, street - 0.2, g + 3.45, 0.7, OK_WHITE, 0.14)
	_ok_front(K6_LOW, Side.WEST)
	_ok_homes("low_west", [1.7], _k6_sills(5), 1.4, 0.8, [1, 1], OK_WHITE)
	# The top floor on Kopernika: a wide studio front behind a planted ledge.
	var width := _ok_front(K6, Side.WEST)
	_ok_homes("west", [1.9, 5.1, 8.35, 11.6, 14.8], [K6_FIRST + K6_STOREY * 8 + 0.85], 1.8, 1.25, [1, 1, 1, 1], OK_WHITE, false, [], 9)
	kit_ledge(0.2, width - 0.2, g + K6_FIRST + K6_STOREY * 8 - 0.05, 0.35, K6_GRID, 0.85)
	# North: ribbed cladding with one column of windows and red panels, shops below.
	width = _ok_front(K6, Side.NORTH)
	_kquad(6.35, 8.25, g + K6_FIRST, g + K6_FIRST + K6_STOREY * 8 + 2.45, 0.03, K6_RED)
	kit_face(0.03)
	_ok_homes("north", [7.3], _k6_sills(9), 1.5, 0.88, [1, 1, 1], OK_WHITE)
	_ok_homes("north_low", [1.75, 4.25], _k6_sills(1), 1.5, 0.85, [1, 1, 1], OK_WHITE)
	kit_face(0.0)
	for rib in 24:
		var u := 0.3 + (width - 0.6) * rib / 23.0
		if u < 6.2 or u > 8.4:
			_kquad(u - 0.05, u + 0.05, g + K6_FIRST + (2.7 if u < 6.2 else 0.4), g + K6_TOP - 0.4, 0.03, K6_WALL.darkened(0.10))
	kit_reel_tag("shop_north", 0, 0)
	kit_curtain_grid(0.4, 9.2, [g + 0.4, g + 3.2], 4, OK_GLASS, Color("#56585a"), [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0)],
			pack_pane(0, 0.0, HOME_PALE), 0.10, 0.12)
	# South: a blank gable with six windows above the lower house, and the lower strip's own column.
	_ok_front(K6, Side.SOUTH)
	_ok_homes("south", [8.4, 10.6], [25.15, 28.45, 31.75], 1.4, 0.62, [1, 1], OK_WHITE, false, [], 8)
	_ok_front(K6_LOW, Side.EAST)
	_ok_homes("low_east", [2.1], _k6_sills(5), 1.4, 0.95, [1, 1, 1], OK_WHITE)
	# Lift room and the aerials.
	width = _ok_front(K6, Side.SOUTH)
	_prism(_lrect(Rect2(4.6, -12.4, 8.8, 4.2)), g + K6_TOP - 0.35, g + K6_TOP + 2.8, K6_WALL, OK_FELT, M_STONE, M_STONE)
	for mast: Vector3 in [Vector3(2.4, -14.2, 4.2), Vector3(3.4, -2.2, 3.0)]:
		var foot := _w(mast.x, mast.y)
		_beam(Vector3(foot.x, g + K6_TOP - 0.3, foot.y), Vector3(foot.x, g + K6_TOP + mast.z, foot.y), 0.12, PAL_ALUMINIUM, false)
	kit_reel_site("")


func _k6_sills(rows: int) -> Array[float]:
	var out: Array[float] = []
	for row in rows:
		out.append(K6_FIRST + K6_STOREY * row + 0.95)
	return out


## A front in a grid of concrete frames: 0 a loggia, 1 a window over a pale panel, 2 the stairs.
func _k6_grid(side: int, face: String, cells: Array, rows: int) -> void:
	var width := _ok_front(K6, side)
	var g := _g
	var parts: Array[float] = []
	var total := 0.0
	for cell: int in cells:
		parts.append([1.15, 1.0, 0.6][cell])
		total += parts[-1]
	var low := g + K6_FIRST
	var high := low + K6_STOREY * rows
	var u := 0.35
	var span := width - 0.7
	for k in cells.size():
		var w := span * parts[k] / total
		var mid := u + w * 0.5
		_kbox(u - 0.14, u + 0.14, 0.0, 0.42, low, high, K6_GRID)
		if int(cells[k]) == 0:
			_kquad(u, u + w, low, high, 0.03, K6_WALL.darkened(0.42))
		for row in rows:
			var floor_y := low + K6_STOREY * row
			kit_reel_tag(face, row + 1, k)
			match int(cells[k]):
				0:
					kit_face(0.03)
					kit_home_window(mid, floor_y + 0.75, 1.7, w * 0.5 - 0.45, [1, 1, 1], OK_WHITE, OK_GLASS)
					kit_face(0.0)
					_kquad(u + 0.14, u + w - 0.14, floor_y + 0.12, floor_y + 1.05, 0.36, K6_RED.lerp(K6_WALL, 0.45) if (row + k) % 3 == 0 else K6_GRID.darkened(0.14))
				1:
					kit_home_window(mid, floor_y + 0.95, 1.5, w * 0.5 - 0.32, [1, 1, 1], OK_WHITE, OK_GLASS)
				_:
					kit_home_window(mid, floor_y + 1.0, 1.3, 0.36, [1], OK_WHITE, OK_GLASS)
		u += w
	_kbox(u - 0.14, u + 0.14, 0.0, 0.42, low, high, K6_GRID)
	for row in rows + 1:
		_kbox(0.21, width - 0.21, 0.0, 0.40, low + K6_STOREY * row - 0.10, low + K6_STOREY * row + 0.10, K6_GRID)


# --- Smolna 10A, the tenement in the yard between Smolna 10 and Młotek ---

func _build_smolna_10a(_site: Dictionary) -> void:
	kit_reel_site("smolna_10a")
	_g = minf(_ground_under(S10A), _ground_under(S10A_WING))
	var g := _g
	_prism(S10A, g - 0.8, g + S10A_EAVE, S10A_WALL, OK_CLEAR, M_STONE, M_STONE)
	_prism(S10A_WING, g - 0.8, g + S10A_WING_EAVE, S10A_WING_WALL, OK_CLEAR, M_STONE, M_STONE)
	_collide(S10A)
	_collide(S10A_WING)
	# The yard side, over the drive to Młotek: pairs of windows, and a bay by the end wall that stands
	# out a little, with one tall window a floor over the door and a narrow light beside it.
	var width := _ok_front(S10A, Side.SOUTH)
	_ok_homes("south", [10.4, 12.5], [1.4, 5.0, 8.5, 12.0], 1.9, 0.52, [1, 1], OK_WHITE, true)
	_ok_homes("south", [10.4, 12.5], [15.6], 1.5, 0.52, [1, 1], OK_WHITE, true, [], 5)
	_kbox(14.0, width, 0.0, 0.5, g - 0.8, g + S10A_EAVE - 0.02, S10A_WALL.lightened(0.04))
	kit_face(0.5)
	_ok_homes("bay", [16.9], [5.0, 8.5, 12.0], 2.1, 0.58, [1, 1], OK_WHITE, true, [], 2)
	_ok_homes("bay", [19.2], [3.4, 7.0, 10.5, 14.0], 1.2, 0.24, [1], OK_WHITE, false, [], 2)
	# The way in is at the foot of the bay, under a small flat canopy (Street View from Smolna, 2026-06).
	kit_door(16.9, g + 0.05, 2.4, 0.65, S10A_WALL.darkened(0.1), S10A_DOOR)
	kit_face(0.0)
	_kbox(15.8, 18.0, 0.5, 1.35, g + 2.8, g + 2.98, S10A_WALL.darkened(0.2))
	# A string course over the ground floor and a darker foot, up to the bay.
	kit_ledge(6.75, 14.0, g + 4.1, 0.24, S10A_WALL.darkened(0.08), 0.12)
	_kquad(6.75, 14.0, g - 0.6, g + 0.75, 0.05, S10A_WALL.darkened(0.14))
	# The end wall to Młotek is blank but for a column of stair lights and two attic windows.
	_ok_front(S10A, Side.EAST)
	_ok_homes("stair", [7.4], [3.7, 7.6, 11.4, 15.2], 0.62, 0.42, [1], OK_WHITE, false, [], 2)
	_ok_homes("attic", [7.4, 10.2], [18.0], 0.95, 0.36, [1], OK_WHITE, false, [], 6)
	# The garden side: seven windows a floor, a string course, and two gabled bays under the eaves.
	_ok_front(S10A, Side.NORTH)
	_ok_homes("north", [2.5, 5.4, 7.1, 10.2, 13.3, 15.1, 17.9], [4.6, 8.2, 11.6], 1.75, 0.48, [1, 1], OK_WHITE, true, [], 2)
	kit_ledge(0.0, width, g + 14.2, 0.28, OK_WHITE, 0.2)
	_ok_homes("north", [2.5, 10.2, 17.9], [15.1], 1.8, 0.45, [1, 1], OK_WHITE, false, [], 5)
	for u: float in [6.25, 14.2]:
		_kbox(u - 1.75, u + 1.75, 0.0, 0.35, g + 14.5, g + 17.5, S10A_WALL.lightened(0.04))
		kit_face(0.35)
		kit_reel_tag("dormer", 5, int(u))
		kit_home_window(u, g + 15.1, 1.8, 1.2, [1, 1, 1], OK_WHITE, OK_GLASS)
		kit_face(0.0)
		kit_pediment(u, 1.95, g + 17.5, 0.65, S10A_WALL, S10A_ROOF)
	_ok_front(S10A, Side.WEST)
	_ok_homes("west", [4.6, 7.4], [12.4, 15.6], 1.2, 0.34, [1], OK_WHITE, false, [], 4)
	# The wing: a round light over one column of windows; its roof falls from the west wall to the yard.
	var wing := _ok_front(S10A_WING, Side.EAST)
	_ok_homes("wing", [wing * 0.52], [3.7, 7.0, 10.3, 13.5], 1.75, 0.55, [1, 1], OK_WHITE, true)
	kit_reel_tag("wing", 5, 0)
	kit_round_window(_w(wing * 0.52, 0.0), _a, _b, g + 16.9, g + 17.4, 0.42, OK_WHITE)
	_ok_front(S10A_WING, Side.WEST)
	_ok_homes("wing_west", [3.0], [12.4, 15.6], 1.2, 0.34, [1], OK_WHITE, false, [], 4)
	_s10a_roofs()
	kit_reel_site("")


## A pale seamed roof with a gable at both ends and a row of stacks along the ridge; the wing's lean-to
## is higher and hipped towards Smolna 10.
func _s10a_roofs() -> void:
	var g := _g
	var width := _ok_front(S10A, Side.SOUTH)
	var deep := S10A[1].distance_to(S10A[2])
	_ok_pitched(width, deep, S10A_EAVE, S10A_RISE, 0.0, 0.0, S10A_ROOF, S10A_WALL, 1.6, 0.6)
	var ridge := g + S10A_EAVE + S10A_RISE
	for u: float in [0.45, 8.6, 12.0, 15.6, width - 0.45]:
		_kbox(u - 0.38, u + 0.38, -deep * 0.5 - 0.8, -deep * 0.5 + 0.8, ridge - 0.7, ridge + 1.3, OK_WHITE)
	_kbox(14.2, 15.0, -3.1, -2.1, ridge - 2.4, ridge - 0.3, OK_WHITE)
	var wing := PackedVector2Array([S10A_WING[3], S10A_WING[0], S10A_WING[1], S10A_WING[2]])
	_lean_to(wing, S10A_WING_EAVE, 2.6, 2.4, S10A_ROOF.darkened(0.06), S10A_WING_WALL, true)
	_ok_front(S10A_WING, Side.WEST)
	_kbox(2.0, 2.9, -2.6, -1.8, g + S10A_WING_EAVE + 0.8, g + S10A_WING_EAVE + 3.0, OK_WHITE)


# --- Kopernika 8/18 ---

func _build_kopernika_8(_site: Dictionary) -> void:
	kit_reel_site("kopernika_8")
	_g = _ground_under(K8)
	var g := _g
	_ok_flat_block(K8, K8_TOP, K8_WALL, K8_ROOF, K8_CREAM)
	_ok_flat_block(K8_NORTH, K8_TOP, K8_WALL, K8_ROOF, K8_CREAM)
	_ok_flat_block(K8_LINK, 22.6, K8_WALL, K8_ROOF, K8_CREAM)
	_k8_front(K8, "west", 12)
	_k8_front(K8_NORTH, "west_far", 12)
	# The south gable: one column of twin windows by the east corner, a glass corner shop.
	var sills: Array[float] = []
	for row in K8_FLOORS:
		sills.append(K8_FIRST + K8_STOREY * row + 0.75)
	var width := _ok_front(K8, Side.SOUTH)
	_ok_homes("south", [7.1, 8.75], sills, 1.4, 0.68, [1, 1], OK_WHITE)
	kit_reel_tag("shop_south", 0, 0)
	kit_curtain_grid(0.3, 4.6, [g + 0.4, g + 2.9], 3, OK_GLASS, Color("#4b4d50"), [Vector2i(0, 0)], pack_pane(0, 0.0, HOME_PALE), 0.08, 0.10)
	# The courtyard front: twin columns of three-light windows on a warmer wall.
	width = _ok_front(K8, Side.EAST)
	_ok_homes("court", [14.5, 20.5, 26.0, 33.5, 39.0, 46.5, 52.0], sills, 1.35, 1.0, [1, 1, 1], OK_WHITE)
	# The recessed link to the corner slab: a stack of red balconies.
	width = _ok_front(K8_LINK, Side.SOUTH)
	for row in 7:
		var deck := g + K8_FIRST + K8_STOREY * row + 0.1
		kit_reel_tag("link", row + 1, 0)
		kit_home_window(width * 0.5, deck + 0.2, 1.95, 1.9, [1, 1, 1, 1], OK_WHITE, OK_GLASS)
		kit_balcony_run(0.5, width - 0.25, deck, Rail.SOLID, K8_LINK_RED, K8_CREAM, 1.2)
	# Lift and stair rooms, all by the courtyard edge.
	width = _ok_front(K8, Side.EAST)
	for room: Vector2 in [Vector2(6.0, 5.4), Vector2(19.0, 5.0), Vector2(32.0, 5.0), Vector2(52.0, 6.0)]:
		_prism(_lrect(Rect2(room.x, -5.0, room.y, 4.4)), g + K8_TOP - 0.35, g + K8_TOP + 2.3, K8_CREAM.darkened(0.1), K8_ROOF, M_STONE, M_STONE)
	width = _ok_front(K8_NORTH, Side.EAST)
	for k in 6:
		_kbox(6.0 + 9.0 * k, 6.8 + 9.0 * k, -7.5, -4.2, g + K8_TOP - 0.35, g + K8_TOP + 0.7, K8_CREAM.darkened(0.08))
	kit_reel_site("")


## The long balcony front on Kopernika: a glazed ground floor, eight decks whose parapets change
## between red and cream every two bays and step sideways each floor, and dividing walls between.
func _k8_front(ring: PackedVector2Array, face: String, bays: int) -> void:
	var width := _ok_front(ring, Side.WEST)
	var g := _g
	var low := g + K8_FIRST
	var high := low + K8_STOREY * K8_FLOORS
	var bay := width / bays
	_kquad(0.0, width, low, high, 0.03, K8_WALL.darkened(0.30))
	kit_face(0.03)
	for row in K8_FLOORS:
		var deck := low + K8_STOREY * row
		for k in bays:
			kit_reel_tag(face, row + 1, k)
			kit_home_window(bay * (k + 0.5), deck + 0.35, 1.85, bay * 0.36, [1, 1, 1], OK_WHITE, OK_GLASS)
	kit_face(0.0)
	for row in K8_FLOORS:
		var deck := low + K8_STOREY * row
		_kbox(0.0, width - 0.12, 0.0, 1.15, deck - 0.16, deck, K8_CREAM)
		for pair in bays / 2:
			var red := (pair + (0 if row < 6 else 1)) % 2 == 0
			_kquad(bay * 2.0 * pair, bay * 2.0 * (pair + 1), deck, deck + 0.95, 1.17, K8_RED if red else K8_CREAM.darkened(0.06))
	for k in range(0 if ring == K8_NORTH else 1, bays + (0 if ring == K8_NORTH else 1)):
		_kbox(maxf(bay * k - 0.08, 0.0), minf(bay * k + 0.08, width), 0.0, 1.12, low, high, K8_CREAM.darkened(0.1))
	_kbox(0.0, width - 0.12, 0.0, 1.15, high, high + 0.2, K8_CREAM)
	kit_reel_tag("shop_" + face, 0, 0)
	var lit: Array[Vector2i] = [Vector2i(1, 0), Vector2i(2, 0), Vector2i(7, 0), Vector2i(12, 0), Vector2i(13, 0), Vector2i(19, 0)]
	kit_curtain_grid(0.4, width - 0.4, [g + 0.4, g + 3.2], bays * 2, OK_GLASS, Color("#4b4d50"), lit, pack_pane(0, 0.0, HOME_PALE), 0.10, 0.12)
