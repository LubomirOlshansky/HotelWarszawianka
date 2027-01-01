extends "res://scripts/landmarks/shared.gd"
## Towarowa 22 (site `towarowa22`): the Wola superblock between Towarowa, Pańska, Miedziana and
## Srebrna, on the old Dom Słowa Polskiego printing works, as it will look when it is finished
## (F, 2026-11-03 and again 2026-12-24: as close to the architects' pictures as we can, the parks
## included). Spec with every measurement: docs/landmarks/specs/towarowa22.md.
##
## Everything stands on the quarter's own street grid, which is turned 9.5 degrees from Towarowa:
## `s` runs from Pańska to Srebrna, `t` from Towarowa to Miedziana, metres from TQ_O. The Office
## House, its pergola and the houses by Miedziana stand on the same grid in the map, and the
## architects' aerial was measured against them. (The first version, 2026-11-16, stood its towers
## along Towarowa, so all of them were askew to the houses already there.)
##
## The trees are native ones (`_tq_plant`), so they turn and drop their leaves with the city's.

const TQ_O := Vector2(-2635.5, 470.0)
const TQ_S := Vector2(0.3200, 0.9474)
const TQ_T := Vector2(0.9474, -0.3200)
## Towarowa's own direction (along the east carriageway, and across it): the base paving follows
## the street, not the grid.
const TQ_ROAD_U := Vector2(0.4719, 0.8815)
const TQ_ROAD_V := Vector2(0.8815, -0.4719)

## Footprints [s0, s1, t0, t1].
const TQ_AFI := [0.0, 29.0, 15.0, 57.0]        # the 150 m office tower on the Pańska corner
const TQ_AFI_LOW := [1.0, 31.0, 57.0, 95.0]    # its 85 m half, a garden on the roof
const TQ_MOTION := [43.0, 74.0, 50.0, 82.0]    # the white 125 m tower of flats
const TQ_RED := [91.0, 116.0, 66.0, 99.0]      # the terracotta tower
const TQ_GREY := [131.0, 154.0, 77.0, 103.0]   # the pale stone tower
const TQ_DUO_B := [99.0, 160.0, 31.0, 56.0]    # two offices on Towarowa, a terrace at the Srebrna end
const TQ_DUO_A := [177.0, 238.0, 43.0, 68.0]
const TQ_WRONIA := [91.0, 154.0, 126.0, 160.0] # the green terraces with six drums on the roof
const TQ_FLATS := [173.0, 243.0, 84.0, 119.0]  # stepped white flats by Srebrna
const TQ_GUT := [171.0, 243.0, 150.0, 205.0]   # two towers with copper crowns round a court
const TQ_HALL := [89.0, 167.0, 178.0, 219.0]   # the printing hall's steel frame over a garden
const TQ_PAVILION := [72.3, 140.7, 220.5, 235.0]
const TQ_PARK := [73.0, 166.0, 236.0, 306.0]
const TQ_OFFICE_HOUSE := [1.0, 71.5, 117.5, 185.0]  # stands since 2025: the glass offices on Pańska
const TQ_PERGOLA := [44.5, 66.7, 180.4, 219.2]  # and the white garden gallery behind them
const TQ_COURT_HOUSE := [173.0, 240.0, 228.5, 303.5]  # beige terraced flats round a court (Miedziana 7)
## The old hall as mapped (its pavilion wing too): what the site takes out of the map.
const TQ_OLD_HALL := [70.0, 169.0, 175.5, 237.5]

## The quarter's ground as a whole, but for the tenement's plot by Pańska.
const TQ_OPEN := [[-4.0, 100.0, 11.0, 186.0], [100.0, 252.0, 27.5, 186.0], [30.8, 173.0, 186.0, 313.0], [173.0, 243.0, 186.0, 313.0]]
## Where the building sites' own dirt and hoardings end: the quarter's ground, and the last strips of the
## sites by Srebrna and Miedziana (their neighbours' cars and drives stay). The rects never overlap.
const TQ_SITE_GROUND := [[-4.0, 100.0, 11.0, 186.0], [100.0, 260.0, 24.5, 186.0], [30.8, 173.0, 186.0, 313.0],
	[173.0, 260.0, 186.0, 214.0], [173.0, 279.0, 214.0, 313.0]]

const TQ_GREEN := Color("#6f9447")
const TQ_LAWN := Color("#79a052")
const TQ_BED := Color("#55793c")
const TQ_PINE := Color("#3f5f3c")
const TQ_BRICK := Color("#b27a62")
const TQ_PALE_PAVING := Color("#cfc6b6")
const TQ_SAND := Color("#dccdab")
const TQ_WATER := Color("#6f93a2")
const TQ_WHITE := Color("#ece9e2")
const TQ_CONCRETE := Color("#d3d0c8")
const TQ_ALU := Color("#dcdedd")
const TQ_RED_FRAME := Color("#bd6152")
const TQ_STONE := Color("#c9c0b2")
const TQ_BRONZE := Color("#4a4540")
const TQ_TEAL := Color("#6fb3b5")
const TQ_COPPER := Color("#9a5b45")
const TQ_YELLOW := Color("#e9c21c")
const TQ_GOLD := Color("#d9ae3c")
const TQ_GLASS := Color("#8fb0c4")
const TQ_GLASS_WARM := Color("#aeb2b0")
const TQ_GLASS_DARK := Color("#4b5a63")
const TQ_CORTEN := Color("#8a5236")

## Trees [s, t, height, crown radius, 1 for a conifer]: rows on the walking streets, the green by Towarowa, the
## garden under the hall's frame and the park. The big ones by Miedziana are the map's own.
const TQ_TREES := [
	# The green between the office tower and the offices on Towarowa.
	[40.0, 20.0, 9.0, 3.0], [48.0, 27.0, 11.0, 3.6], [57.0, 22.0, 8.0, 2.7], [66.0, 30.0, 10.0, 3.3], [76.0, 25.0, 9.0, 3.0],
	[84.0, 33.0, 11.0, 3.5], [90.0, 27.0, 8.0, 2.6], [52.0, 38.0, 9.0, 3.0], [72.0, 41.0, 10.0, 3.2], [84.0, 45.0, 8.0, 2.8],
	# Along Towarowa in front of the two offices.
	[102.0, 26.0, 8.0, 2.4], [113.0, 27.8, 8.0, 2.4], [124.0, 29.0, 8.0, 2.4], [135.0, 28.0, 8.0, 2.4], [146.0, 29.0, 8.0, 2.4],
	[186.0, 40.2, 8.0, 2.4], [199.0, 40.5, 8.0, 2.4],
	# Nowa Wronia, both sides, and the lanes between the towers.
	[34.0, 101.0, 7.5, 2.3], [50.0, 101.0, 7.5, 2.3], [62.0, 101.0, 7.5, 2.3], [79.0, 60.0, 8.0, 2.5], [79.0, 74.0, 8.0, 2.5],
	[79.0, 88.0, 8.0, 2.5], [80.0, 100.0, 9.0, 2.8], [122.0, 72.0, 8.0, 2.6], [123.0, 86.0, 9.0, 2.8], [122.0, 98.0, 8.0, 2.6],
	[96.0, 106.0, 7.5, 2.3], [108.0, 106.0, 7.5, 2.3], [120.0, 107.0, 7.5, 2.3], [100.0, 121.5, 7.0, 2.1], [114.0, 121.5, 7.0, 2.1],
	[128.0, 121.5, 7.0, 2.1], [142.0, 121.5, 7.0, 2.1], [164.0, 74.0, 8.0, 2.6], [164.0, 90.0, 8.0, 2.6], [164.0, 108.0, 8.0, 2.6],
	[180.0, 77.0, 8.0, 2.6], [196.0, 77.0, 8.0, 2.6], [212.0, 77.0, 8.0, 2.6], [228.0, 77.0, 8.0, 2.6],
	[182.0, 142.0, 8.0, 2.6], [198.0, 141.0, 8.0, 2.6], [214.0, 142.0, 8.0, 2.6], [230.0, 141.0, 8.0, 2.6],
	# The squares between the houses.
	[176.0, 126.5, 8.0, 2.6], [214.0, 126.5, 8.0, 2.6], [235.0, 126.5, 8.0, 2.6], [247.0, 100.0, 8.0, 2.7], [248.0, 113.0, 9.0, 2.9],
	[168.5, 44.0, 8.0, 2.6], [168.5, 58.0, 8.0, 2.6], [122.0, 60.0, 8.0, 2.5], [138.0, 113.0, 7.5, 2.4], [153.0, 111.0, 7.5, 2.4],
	[161.0, 98.0, 8.0, 2.6], [38.0, 112.0, 8.0, 2.6], [58.0, 114.5, 8.0, 2.6], [170.5, 183.0, 8.0, 2.4], [170.5, 200.0, 8.0, 2.4],
	# The lawns: at the white tower's foot, before the garden gallery, along Srebrna.
	[39.0, 88.0, 9.0, 2.9], [46.0, 94.0, 8.0, 2.6], [53.0, 87.5, 10.0, 3.1], [61.0, 93.0, 9.0, 2.9], [68.0, 89.0, 8.0, 2.6],
	[84.5, 138.0, 9.0, 2.8], [76.0, 152.0, 10.0, 3.1], [85.0, 172.0, 9.0, 2.9], [75.0, 192.0, 10.0, 3.1], [84.5, 192.0, 8.0, 2.6], [76.0, 210.0, 9.0, 2.9],
	[248.0, 88.0, 11.0, 3.4], [248.0, 148.0, 12.0, 3.6], [248.0, 157.0, 11.0, 3.4], [248.0, 166.0, 12.0, 3.6], [248.0, 176.0, 11.0, 3.3],
	[248.0, 186.0, 12.0, 3.6], [248.0, 196.0, 11.0, 3.4], [248.0, 206.0, 12.0, 3.6], [247.0, 218.0, 11.0, 3.4], [246.5, 236.0, 12.0, 3.6],
	[246.5, 248.0, 11.0, 3.4], [246.5, 262.0, 12.0, 3.6], [246.5, 276.0, 11.0, 3.4], [246.5, 290.0, 12.0, 3.6],
	# The court of the flats by Miedziana.
	[202.0, 258.0, 8.0, 2.7], [212.0, 266.0, 9.0, 3.0], [203.0, 273.0, 7.5, 2.5],
	# The garden round the Office House's gallery.
	[37.0, 190.0, 9.0, 3.0], [34.0, 201.0, 8.0, 2.7], [38.0, 212.0, 9.0, 3.0], [27.0, 194.0, 8.0, 2.7], [35.0, 179.0, 8.0, 2.6],
	# Gutenberga's court and the lane to Miedziana.
	[210.0, 176.0, 8.0, 2.8], [203.0, 182.0, 7.0, 2.4], [214.0, 184.0, 7.0, 2.4], [163.0, 150.0, 7.5, 2.4], [163.0, 166.0, 7.5, 2.4],
	[180.0, 212.0, 8.0, 2.6], [194.0, 213.0, 9.0, 2.8], [208.0, 212.0, 8.0, 2.6], [222.0, 214.0, 9.0, 2.8], [236.0, 212.0, 8.0, 2.6],
	# The garden between the terraces and the hall.
	[96.0, 168.0, 9.0, 3.0], [106.0, 171.0, 8.0, 2.7], [117.0, 167.0, 10.0, 3.2], [129.0, 171.0, 8.0, 2.7], [140.0, 167.0, 9.0, 3.0],
	[150.0, 171.0, 8.0, 2.7],
	# Under the steel frame.
	[126.0, 186.0, 9.0, 3.0], [135.0, 196.0, 8.0, 2.8], [127.0, 207.0, 9.0, 3.0], [147.0, 188.0, 8.0, 2.8], [157.0, 201.0, 9.0, 3.0],
	[146.0, 210.0, 8.0, 2.8],
	# The park: four old red oaks, then the dense edges.
	[92.0, 254.0, 14.0, 5.2], [128.0, 258.0, 15.0, 5.5], [146.0, 243.0, 14.0, 5.0], [86.0, 284.0, 13.0, 4.8],
	[78.0, 262.0, 9.0, 3.2], [80.0, 272.0, 8.0, 2.8], [80.0, 293.0, 9.0, 3.0], [92.0, 296.0, 8.0, 2.8], [101.0, 299.0, 9.0, 3.1],
	[112.0, 296.0, 10.0, 3.3], [121.0, 301.0, 8.0, 2.8], [131.0, 297.0, 9.0, 3.1], [141.0, 301.0, 10.0, 3.3], [150.0, 296.0, 8.0, 2.8],
	[159.0, 301.0, 9.0, 3.1], [162.0, 288.0, 8.0, 2.8], [154.0, 282.0, 10.0, 3.3], [162.0, 272.0, 9.0, 3.0], [156.0, 262.0, 8.0, 2.8],
	[162.0, 246.0, 9.0, 3.0], [148.0, 289.0, 9.0, 3.1], [118.0, 284.0, 8.0, 2.8], [139.0, 266.0, 8.0, 2.8], [113.0, 268.0, 7.0, 2.5],
	[146.0, 272.0, 9.0, 3.1], [104.0, 289.0, 8.0, 2.7], [126.0, 290.0, 9.0, 3.0],
	# The thicket round its edges, a third of it pines (the last number).
	[76.0, 246.0, 10.0, 2.4, 1], [75.5, 255.0, 9.0, 3.0], [76.0, 268.0, 11.0, 2.6, 1], [76.0, 279.0, 10.0, 3.2], [77.0, 288.0, 12.0, 2.8, 1],
	[164.0, 252.0, 10.0, 2.4, 1], [165.0, 259.0, 9.0, 3.0], [165.0, 266.0, 11.0, 2.6, 1], [164.0, 280.0, 9.0, 3.0], [156.0, 290.0, 12.0, 2.8, 1],
	[86.0, 299.0, 9.0, 3.0], [96.0, 302.0, 11.0, 2.6, 1], [105.0, 303.0, 9.0, 3.0], [116.0, 303.0, 12.0, 2.8, 1], [126.0, 298.0, 10.0, 3.2],
	[137.0, 296.0, 11.0, 2.6, 1], [152.0, 302.0, 10.0, 3.2], [163.0, 296.0, 11.0, 2.6, 1], [122.0, 288.5, 8.0, 2.6], [98.0, 268.5, 8.0, 2.6],
	[153.0, 276.0, 9.0, 3.0], [110.0, 291.0, 9.0, 2.2, 1],
	# The green corner by Miedziana.
	[258.0, 280.0, 9.0, 3.0], [266.0, 277.0, 8.0, 2.7], [259.0, 297.0, 10.0, 3.2], [267.0, 291.0, 9.0, 2.9],
]


# --- the frame and the site ---------------------------------------------------------------------

## Back to the quarter's grid (the kit's fronts leave their own frame behind).
func _tq_axes() -> void:
	_o = TQ_O
	_a = TQ_S
	_b = TQ_T
	_face = 0.0


func _tq_ring(r: Array, grow := 0.0) -> PackedVector2Array:
	_tq_axes()
	return _lpoly([[r[0] - grow, r[2] - grow], [r[1] + grow, r[2] - grow], [r[1] + grow, r[3] + grow], [r[0] - grow, r[3] + grow]])


func _find_towarowa22() -> void:
	var zone: Array = []
	for r: Array in [TQ_AFI, TQ_AFI_LOW, TQ_MOTION, TQ_RED, TQ_GREY, TQ_DUO_B, TQ_DUO_A, TQ_WRONIA, TQ_FLATS, TQ_GUT,
			TQ_OLD_HALL, TQ_PARK, TQ_OFFICE_HOUSE, TQ_PERGOLA, TQ_COURT_HOUSE]:
		zone.append(_tq_ring(r))
	_add_site("towarowa22", zone)
	# The building sites' fences, dirt, parked cars and service lanes go with them (the old
	# tenement's own yard by Pańska stays as it is).
	for r: Array in TQ_SITE_GROUND:
		var ground := _tq_ring(r)
		site_free.append([ground, _box_of([ground])])
	for r: Array in TQ_OPEN:
		var open := _tq_ring(r)
		parked_free.append([open, _box_of([open])])
		lane_free.append([open, _box_of([open])])
	# The 2023 laser scan's trees on the building site stay out of the new blocks.
	for r: Array in [TQ_AFI, TQ_AFI_LOW, TQ_MOTION, TQ_RED, TQ_GREY, TQ_DUO_B, TQ_DUO_A, TQ_WRONIA, TQ_FLATS,
			TQ_PAVILION, TQ_OFFICE_HOUSE, TQ_PERGOLA]:
		var poly := _tq_ring(r, 1.5)
		tree_free.append([poly, 0.0, _box_of([poly])])
	# Two courts keep their trees: the blocks round them are taken one by one.
	for r: Array in TQ_GUT_PARTS + TQ_COURT_PARTS:
		var poly := _tq_ring(r, 1.5)
		tree_free.append([poly, 0.0, _box_of([poly])])


func _build_towarowa22(_site: Dictionary) -> void:
	_tq_plant()
	var g := INF
	for r: Array in [TQ_AFI, TQ_DUO_A, TQ_GUT, TQ_OLD_HALL, TQ_PARK]:
		g = minf(g, _ground_under(_tq_ring(r)))
	_g = g
	_tq_office_tower(_tq_base([TQ_AFI, TQ_AFI_LOW]))
	_tq_motion(_tq_base([TQ_MOTION]))
	_tq_red(_tq_base([TQ_RED]))
	_tq_grey(_tq_base([TQ_GREY]))
	_tq_duo(TQ_DUO_B, _tq_base([TQ_DUO_B]), TQ_CONCRETE, Color("#7d7a73"))
	_tq_duo(TQ_DUO_A, _tq_base([TQ_DUO_A]), TQ_TEAL, TQ_BRONZE)
	_tq_wronia(_tq_base([TQ_WRONIA]))
	_tq_flats(_tq_base(TQ_FLATS_PARTS))
	_tq_gutenberga(_tq_base(TQ_GUT_PARTS))
	var office := _tq_base([[2.0, 48.5, 118.5, 184.4], [48.5, 70.7, 123.0, 179.7]])
	_tq_office_house(office)
	_tq_pergola(office)
	_tq_court_house(_tq_base(TQ_COURT_PARTS))
	_tq_streets()
	_tq_hall(g)
	_tq_pavilion(_tq_base([TQ_PAVILION]))
	_tq_park(g)
	_tq_crane(g)
	_tq_axes()
	_mode = M_STONE


## The level a house of `parts` (rects) stands on: the mean of the ground round them, with a plinth
## down to the lowest of it. (The building pits are filled in map_builder.gd GRID_HOLD_RINGS.)
func _tq_base(parts: Array) -> float:
	var sum := 0.0
	var count := 0
	var low := INF
	_tq_axes()
	for r: Array in parts:
		var ring := _tq_ring(r)
		for i in ring.size():
			for k in 8:
				var p := ring[i].lerp(ring[(i + 1) % ring.size()], k / 8.0)
				var h: float = map.terrain_height(p.x, p.y)
				sum += h
				low = minf(low, h)
				count += 1
	var base := sum / count
	if base - low > 0.1:
		for r: Array in parts:
			var plinth := _ring_out(_tq_ring(r), -0.12)
			_prism(plinth, low - 0.3, base, TQ_CONCRETE.darkened(0.25), Color(0, 0, 0, 0), M_STONE)
			_tq_plinth_solid(plinth, base)
	return base


## Where the ground falls away under a plinth, its edge is a wall: a block set back from it (the office
## tower's lobby) has its own collider metres further in.
func _tq_plinth_solid(ring: PackedVector2Array, base: float) -> void:
	const STEP := 0.3
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var n := maxi(1, ceili(a.distance_to(b) / 2.0))
		for k in n:
			var p := a.lerp(b, float(k) / n)
			var q := a.lerp(b, float(k + 1) / n)
			var gp: float = map.terrain_height(p.x, p.y)
			var gq: float = map.terrain_height(q.x, q.y)
			if base - minf(gp, gq) < STEP:
				continue
			map._solid(&"landmark", [Vector3(p.x, gp - 0.5, p.y), Vector3(q.x, gq - 0.5, q.y), Vector3(q.x, base, q.y),
					Vector3(p.x, gp - 0.5, p.y), Vector3(q.x, base, q.y), Vector3(p.x, base, p.y)], _r2)


## The quarter's trees go into the city's own tree list, so they take its seasons (the way
## Powiśle's lawn does, landmarks/railway.gd `_pow_plantings`).
func _tq_plant() -> void:
	_tq_axes()
	var trees: Array = map.data.get("trees3d", [])
	var crowns: Array = map.data.get("trees3d_crown", [])
	for tree: Array in TQ_TREES:
		var at := _w(tree[0], tree[1])
		if _near.has_area() and not _near.has_point(at):
			continue
		while crowns.size() < trees.size() / 6:
			crowns.append(100)
		var h: float = tree[2]
		trees.append_array([at.x, at.y, h, float(tree[3]), h * 0.3, 1 if tree.size() > 4 else 0])
		crowns.append(100)
	map.data["trees3d"] = trees
	map.data["trees3d_crown"] = crowns


# --- what every house is made of ----------------------------------------------------------------

## The four sides of a footprint as fronts: calls `draw` with (side, width) in each front's frame,
## side 0 towards Towarowa (t0), 1 Srebrna (s1), 2 Miedziana (t1), 3 Pańska (s0).
func _tq_sides(r: Array, draw: Callable) -> void:
	_tq_fronts(_tq_ring(r), draw)


## Every edge of an outline as a front, `draw` called with (edge number, width).
func _tq_fronts(ring: PackedVector2Array, draw: Callable) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		if a.distance_to(b) < 0.8:
			continue
		draw.call(i, kit_front_out(a, b, _out(ring, a, b)))
	_tq_axes()


## The outlines that footprints standing against each other make together, in world metres.
## Drawn as one, or their slabs and walls would lie inside each other where they touch.
func _tq_union(rects: Array) -> Array[PackedVector2Array]:
	var shapes: Array[PackedVector2Array] = []
	for r: Array in rects:
		var shape := _tq_rect_points(r)
		var apart: Array[PackedVector2Array] = []
		for other in shapes:
			var joined := Geometry2D.merge_polygons(shape, other)
			if joined.size() == 1:
				shape = joined[0]
			else:
				apart.append(other)
		apart.append(shape)
		shapes = apart
	_tq_axes()
	var out: Array[PackedVector2Array] = []
	for shape in shapes:
		var ring := PackedVector2Array()
		for p in shape:
			ring.append(_wl(p))
		out.append(ring)
	return out


## A floor slab all round a block, `proud` metres out: its edge and the strip of its top.
func _tq_slab(ring: PackedVector2Array, y: float, thick: float, proud: float, col: Color, top := Color(0, 0, 0, 0)) -> void:
	var outer := _ring_out(ring, proud)
	_prism(outer, y - thick, y, col, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	_strip(ring, outer, y, top if top.a > 0.0 else col.darkened(0.08))


## A framed block: the wall, a pane in every bay of every floor, a slab at every floor line and
## (with `pier`) uprights between the bays. `look`: wall, frame, glass, bay, win (pane height),
## wide (pane share of the bay), slab, proud, pier, planted, use, foot (glass storey height).
func _tq_block(r: Array, y0: float, floors: int, storey: float, look: Dictionary) -> float:
	return _tq_block_on(_tq_ring(r), y0, floors, storey, look)


## The same on any outline.
func _tq_block_on(ring: PackedVector2Array, y0: float, floors: int, storey: float, look: Dictionary) -> float:
	var foot: float = look.get("foot", 0.0)
	var top := y0 + foot + floors * storey
	var frame: Color = look["frame"]
	var glass: Color = look["glass"]
	var win: float = look["win"]
	var pier: float = look.get("pier", 0.0)
	var bay_step: float = look["bay"]
	_prism(ring, y0, top, look["wall"], Color(0, 0, 0, 0), M_STONE)
	_tq_fronts(ring, func(_side: int, width: float) -> void:
		kit_use(look["use"])
		var n := maxi(1, roundi(width / bay_step))
		var step := width / n
		var cols: Array = []
		for k in n:
			cols.append((k + 0.5) * step)
		var rows: Array = []
		for f in floors:
			rows.append(y0 + foot + f * storey + (storey - win) * 0.55)
		kit_panes(cols, rows, step * float(look["wide"]), win, glass)
		if foot > 0.0:
			kit_lobby(0.8, width - 0.8, foot - 0.5, Color("#ffdca8"))
		if pier > 0.0:
			for k in n + 1:
				var u := clampf(k * step, pier * 0.5, width - pier * 0.5)
				kit_proud_block(u - pier * 0.5, u + pier * 0.5, float(look["proud"]) * 0.75, y0, top, frame))
	var planted: Color = look.get("planted", Color(0, 0, 0, 0))
	# `on_top`: the block stands on another whose top slab is already there.
	for f in range(1 if look.get("on_top", false) else 0, floors + 1):
		_tq_slab(ring, y0 + foot + f * storey, look["slab"], look["proud"], frame, planted)
	return top


## Volumes of different heights that touch, [s0, s1, t0, t1, floors...]: one outline for as long
## as they climb together, then what is left of it, and so on.
func _tq_stepped(parts: Array, y0: float, storey: float, look: Dictionary) -> void:
	var steps: Array[int] = []
	for p: Array in parts:
		if not int(p[4]) in steps:
			steps.append(int(p[4]))
	steps.sort()
	var done := 0
	var y := y0
	for upto in steps:
		var band := look.duplicate()
		if done > 0:
			band["foot"] = 0.0
			band["on_top"] = true
		var top := y
		for ring in _tq_union(parts.filter(func(p: Array) -> bool: return int(p[4]) >= upto)):
			top = _tq_block_on(ring, y, upto - done, storey, band)
		y = top
		done = upto


## A flat roof inside a low parapet: `col` over the whole plan, `parapet` high walls round it.
func _tq_roof(ring: PackedVector2Array, y: float, col: Color, parapet: float, edge: Color) -> void:
	_mode = M_STONE
	_cap(ring, y + 0.05, col)
	if parapet > 0.0:
		var inner := _ring_out(ring, -0.35)
		_prism(ring, y, y + parapet, edge, Color(0, 0, 0, 0), M_STONE)
		_strip(inner, ring, y + parapet, edge.lightened(0.05))
		for i in inner.size():
			var a := inner[i]
			var b := inner[(i + 1) % inner.size()]
			_wall(a, b, y, y + parapet, -_out(inner, a, b), edge.darkened(0.12))


## A box in the grid by its corners.
func _tq_box(s0: float, s1: float, t0: float, t1: float, y0: float, y1: float, col: Color, top := Color(0, 0, 0, 0),
		mode := M_STONE) -> void:
	_tq_axes()
	_lbox((s0 + s1) * 0.5, (t0 + t1) * 0.5, (s1 - s0) * 0.5, (t1 - t0) * 0.5, y0, y1, col, mode, top)


## A low round bush or a roof pine: a five-sided drum closing to a point's width.
func _tq_bush(s: float, t: float, y: float, r: float, h: float, col: Color) -> void:
	_tq_axes()
	_mode = M_STONE
	var c := _w(s, t)
	_frustum(_circle(c, r, 5), y, _circle(c, r * 0.45, 5), y + h, col, col.lightened(0.07))


## Bushes and small pines spread over a roof garden, the same every time (`salt` picks another set).
func _tq_roof_garden(r: Array, y: float, count: int, salt: float) -> void:
	var taken: Array[Vector2] = []
	for k in count:
		var a := _hash01(k + salt, 1.7)
		var b := _hash01(k * 1.9 + salt, 5.3)
		var s := lerpf(r[0], r[1], a)
		var t := lerpf(r[2], r[3], b)
		if taken.any(func(o: Vector2) -> bool: return o.distance_to(Vector2(s, t)) < 2.2):
			continue
		taken.append(Vector2(s, t))
		if k % 4 == 0:
			_tq_bush(s, t, y, 1.5, 4.2, TQ_PINE)
		else:
			_tq_bush(s, t, y, 1.0 + 0.6 * b, 1.1, TQ_BED if k % 3 == 0 else TQ_GREEN.darkened(0.12))


# --- the towers ---------------------------------------------------------------------------------

## The office tower on the Pańska corner: "two stacks of books". Glass from floor to floor behind
## pale slabs that slide a little out of line from one group of floors to the next, a tall lit
## lobby under a planted canopy, a deep flat cap, and a garden on the roof of the 85 m half.
func _tq_office_tower(g: float) -> void:
	var storey := 3.75
	var y0 := g + 9.0
	for part: Array in [[TQ_AFI, 37], [TQ_AFI_LOW, 20]]:
		var ring := _tq_ring(part[0])
		var inner := _ring_out(ring, -1.6)
		_prism(inner, g, y0, Color("#fff0d4"), Color(0, 0, 0, 0), M_PAVILION)
		_collide(inner)
		_prism(ring, y0, y0 + int(part[1]) * storey, Color("#5b7482"), Color(0, 0, 0, 0), skin_use(S_DARK, Use.OFFICE))
	for f in 38:
		var slide: float = [0.0, 0.7, -0.4, 0.5, -0.7, 0.3, -0.5, 0.6][floori(f / 5.0) % 8]
		var deep := f % 5 == 0
		var proud := 1.9 if deep else 1.05
		var plates: Array = []
		for part: Array in [[TQ_AFI, 1.0], [TQ_AFI_LOW, -1.0]].slice(0, 2 if f <= 20 else 1):
			var r: Array = part[0]
			var ds: float = slide * 0.8 * float(part[1])
			var dt: float = slide * 0.6 * float(part[1])
			plates.append([r[0] - proud + ds, r[1] + proud + ds, r[2] - proud + dt, r[3] + proud + dt])
		var y := y0 + f * storey
		for plate in _tq_union(plates):
			_prism(plate, y - (0.75 if deep else 0.5), y, TQ_ALU.lightened(0.3), TQ_GREEN if f == 0 else TQ_ALU.darkened(0.06), M_STONE, M_STONE)
			if f == 0:
				_soffit(plate, y - 0.75, Color("#b9a184"))
	# Planting in short stretches on the deep slabs, and offices at work: runs of lit floors, most of
	# them in the lower two thirds.
	for part: Array in [[TQ_AFI, 37], [TQ_AFI_LOW, 20]]:
		_tq_sides(part[0], func(side: int, width: float) -> void:
			for f in int(part[1]):
				var y := y0 + f * storey
				if f in [5, 10]:
					for k in 2:
						var u := width * (0.12 + 0.5 * k + 0.2 * _hash01(f + side, k))
						kit_proud_block(u, u + 4.5, 1.5, y, y + 0.7, TQ_GREEN, 1)
				if _hash01(f * 3.1 + side, 7.3) < (0.46 if f < 22 else 0.14):
					var from := width * 0.4 * _hash01(f, side + 2.2)
					var to := minf(width - 0.6, from + width * (0.4 + 0.5 * _hash01(f + 9.1, side)))
					_kquad(from + 0.6, to, y + 0.15, y + storey - 0.85, 0.06, Color("#6d8794"), pack_pane(PANE_OFFICE_ROOM, 0.3 * _hash01(f, 1.1), 0.35)))
	# The cap of the tall half and its garden.
	var top_y := g + 9.0 + 37 * storey
	var cap := _tq_ring(TQ_AFI, 1.6)
	var crown := _tq_ring(TQ_AFI, -0.8)
	_prism(crown, top_y, top_y + 4.0, TQ_GLASS_DARK, Color(0, 0, 0, 0), M_STONE)
	_prism(cap, top_y + 2.6, top_y + 5.0, TQ_ALU.lightened(0.35), Color(0, 0, 0, 0), M_STONE)
	_soffit(cap, top_y + 2.6, TQ_ALU.darkened(0.2))
	_mode = M_STONE
	_strip(_tq_ring(TQ_AFI, -1.0), cap, top_y + 5.0, TQ_ALU)
	_tq_roof(_tq_ring(TQ_AFI, -1.0), top_y + 3.6, TQ_GREEN, 0.0, TQ_ALU)
	for i in 4:
		var hole := _tq_ring(TQ_AFI, -1.0)
		var a := hole[i]
		var b := hole[(i + 1) % 4]
		_wall(a, b, top_y + 3.6, top_y + 5.0, -_out(hole, a, b), TQ_ALU.darkened(0.12))
	_tq_box(4.0, 25.0, 18.0, 19.2, top_y + 3.6, top_y + 6.2, TQ_ALU)
	_tq_box(9.0, 20.0, 28.0, 40.0, top_y + 3.6, top_y + 6.6, TQ_WHITE, TQ_CONCRETE)
	_tq_roof_garden([3.0, 26.0, 21.0, 54.0], top_y + 3.6, 16, 3.0)
	# The lower half: a planted deck with paths, pines and a pergola.
	var low_y := g + 9.0 + 20 * storey
	_tq_roof(_tq_ring(TQ_AFI_LOW, 0.6), low_y + 0.2, TQ_GREEN, 1.0, TQ_ALU)
	for x: float in [9.0, 16.0, 23.0]:
		_tq_box(x - 0.7, x + 0.7, 61.0, 91.0, low_y + 0.2, low_y + 0.36, TQ_SAND, TQ_SAND)
	_tq_box(9.7, 22.3, 75.0, 76.4, low_y + 0.2, low_y + 0.4, TQ_SAND, TQ_SAND)
	_tq_roof_garden([3.0, 29.0, 60.0, 93.0], low_y + 0.25, 34, 11.0)
	# The canopy towards the green, planted, on two posts.
	_tq_box(29.0, 37.5, 20.0, 50.0, g + 4.6, g + 5.2, TQ_ALU, TQ_GREEN)
	for t: float in [22.0, 35.0, 48.0]:
		_tq_box(36.2, 36.7, t, t + 0.5, g, g + 4.6, TQ_ALU)
	kit_aviation([Vector3(_w(1.0, 16.0).x, top_y + 5.4, _w(1.0, 16.0).y), Vector3(_w(28.0, 56.0).x, top_y + 5.4, _w(28.0, 56.0).y)])
	# The address over the lobby, towards the green and Pańska.
	var k := 2.4 / (Neon.ROW_H * Neon.PIXEL)
	var at := _w(-1.9, 36.0)
	signs.append(["TOWAROWA 22", Vector3(at.x, g + 6.6, at.y), Vector3(-TQ_S.x, 0.0, -TQ_S.y), k, Color(1.0, 0.82, 0.55)])


## The white tower of flats: four square corners with a slot in the middle of every side. In the
## slots and at the corners glazed bays and open terraces trade places floor by floor over copper
## soffits, which winds round the shaft like a spiral. Four plain white cubes for a crown.
func _tq_motion(g: float) -> void:
	var r := TQ_MOTION
	var cs: float = (r[0] + r[1]) * 0.5
	var ct: float = (r[2] + r[3]) * 0.5
	var foot := 5.0
	var storey := 3.55
	var floors := 31
	var top := g + foot + floors * storey
	_tq_axes()
	# The plan: the square with its four slots, 5 m wide and 3 m deep.
	var plan := _lpoly([[r[0], r[2]], [cs - 2.5, r[2]], [cs - 2.5, r[2] + 3.0], [cs + 2.5, r[2] + 3.0], [cs + 2.5, r[2]], [r[1], r[2]],
			[r[1], ct - 2.5], [r[1] - 3.0, ct - 2.5], [r[1] - 3.0, ct + 2.5], [r[1], ct + 2.5], [r[1], r[3]],
			[cs + 2.5, r[3]], [cs + 2.5, r[3] - 3.0], [cs - 2.5, r[3] - 3.0], [cs - 2.5, r[3]], [r[0], r[3]],
			[r[0], ct + 2.5], [r[0] + 3.0, ct + 2.5], [r[0] + 3.0, ct - 2.5], [r[0], ct - 2.5]])
	_prism(_ring_out(plan, -1.2), g, g + foot, Color("#fff0d4"), Color(0, 0, 0, 0), M_PAVILION)
	_prism(plan, g + foot, top, TQ_WHITE, TQ_CONCRETE, M_STONE)
	_collide(_tq_ring(r))
	_soffit(plan, g + foot, Color("#c9b79d"))
	_tq_sides(r, func(side: int, width: float) -> void:
		kit_use(Use.FLAT)
		var half := (width - 5.0) * 0.5
		# The slot's cheeks are glass too: from above they are all of it one sees.
		_mode = M_STONE
		for cheek: float in [-1.0, 1.0]:
			var u := width * 0.5 + 2.46 * cheek
			_wall(_w(u, -0.05), _w(u, -2.9), g + foot, top, -_a * cheek, Color("#a5a8a6"))
		for f in floors:
			var y := g + foot + f * storey
			var turn := (f / 2 + side) % 2 == 0
			# Three homes in five have someone in.
			var home := func(k: int) -> bool: return _hash01(f * 2.7 + k, side * 5.1 + 0.3) < 0.58
			for part in 2:
				var u0 := 0.0 if part == 0 else width - half
				# A wide window and a narrow one, swapped on the next floor.
				var wide := u0 + (half * 0.36 if turn == (part == 0) else half * 0.64)
				var narrow := u0 + (half * 0.80 if turn == (part == 0) else half * 0.20)
				kit_panes([wide], [y + 0.55], half * 0.50, 2.45, TQ_GLASS_WARM, 0.05, home.call(part))
				kit_panes([narrow], [y + 0.55], half * 0.20, 2.45, TQ_GLASS_WARM, 0.05, home.call(part + 2))
			# The bay beside the slot: glazed on one side, a terrace on the other.
			var bay_u := half - 1.6 if turn else width - half + 1.6
			_kbox(bay_u - 1.9, bay_u + 1.9, 0.0, 2.1, y - 0.25, y + 0.55, TQ_WHITE.lightened(0.04))
			_kquad(bay_u - 1.75, bay_u + 1.75, y + 0.55, y + 2.9, 2.02, TQ_GLASS_WARM, _lit(bay_u, y) if home.call(4) else pack_pane(1, 0.99, 0.75))
			_kquad(bay_u - 1.9, bay_u + 1.9, y - 0.42, y - 0.25, 2.1, TQ_COPPER)
			# The slot's own window, deep in shade.
			_kquad(width * 0.5 - 2.1, width * 0.5 + 2.1, y + 0.4, y + 3.0, -2.95, TQ_GLASS_DARK, _lit(width * 0.5, y) if home.call(5) else pack_pane(1, 0.99, 0.75))
			var rail_u := width - half + 1.6 if turn else half - 1.6
			_kbox(rail_u - 1.9, rail_u + 1.9, 0.0, 1.8, y - 0.2, y, TQ_WHITE)
			_kquad(rail_u - 1.9, rail_u + 1.9, y, y + 1.0, 1.8, TQ_WHITE.darkened(0.1))
			_kquad(rail_u - 1.9, rail_u + 1.9, y - 0.36, y - 0.2, 1.8, TQ_COPPER)
			# The corner terrace, on every second floor of this side.
			if turn:
				_kbox(width - 2.6, width + 1.1, 0.0, 1.1, y - 0.22, y, TQ_WHITE)
				_kquad(width - 2.6, width + 1.1, y, y + 1.0, 1.1, TQ_WHITE.darkened(0.1))
				_kquad(width - 2.6, width + 1.1, y - 0.4, y - 0.22, 1.1, TQ_COPPER))
	# The crown: four cubes, no two the same height, a dark deck between them.
	for c: Array in [[r[0], cs - 1.6, r[2], ct - 1.6, 8.6], [cs + 1.6, r[1], r[2], ct - 1.6, 6.6], [r[0], cs - 1.6, ct + 1.6, r[3], 7.2],
			[cs + 1.6, r[1], ct + 1.6, r[3], 9.4]]:
		_tq_box(float(c[0]) + 0.6, float(c[1]) - 0.6, float(c[2]) + 0.6, float(c[3]) - 0.6, top, top + float(c[4]), TQ_WHITE.lightened(0.06), TQ_CONCRETE)
	_tq_box(cs - 5.0, cs + 5.0, ct - 5.0, ct + 5.0, top, top + 4.6, TQ_GLASS_DARK)
	kit_aviation([Vector3(_w(r[1] - 2.0, r[3] - 2.0).x, top + 9.8, _w(r[1] - 2.0, r[3] - 2.0).y)])


## The terracotta tower: one red frame from the pavement to the crown, wide windows in it, open
## terraces behind the lower half's frame, and a closed crown that rises in round waves.
func _tq_red(g: float) -> void:
	var look := {"wall": TQ_RED_FRAME.darkened(0.16), "frame": TQ_RED_FRAME, "glass": Color("#a9b4bb"), "bay": 4.2, "win": 2.35,
			"wide": 0.74, "slab": 0.62, "proud": 0.85, "pier": 0.62, "use": Use.FLAT, "foot": 5.0}
	var top := _tq_block(TQ_RED, g, 29, 3.4, look)
	var ring := _tq_ring(TQ_RED)
	_collide(ring)
	_mode = M_STONE
	# The crown: two storeys of closed half-columns, 4 m apart, round on top, seen from both sides.
	var back := _ring_out(ring, -1.0)
	_cap(back, top + 5.0, TQ_GREEN)
	for i in 4:
		var a := ring[i]
		var b := ring[(i + 1) % 4]
		var out := _out(ring, a, b)
		var waves := maxi(1, roundi(a.distance_to(b) / 4.2))
		for k in waves * 4:
			var bulge: Array[float] = [absf(sin(PI * float(k % 4) / 4.0)), absf(sin(PI * float(k % 4 + 1) / 4.0))]
			var foot: Array[Vector2] = []
			for m in 2:
				foot.append(a.lerp(b, float(k + m) / (waves * 4)) + out * (0.35 + 0.95 * bulge[m]))
			var tops: Array[float] = [top + 7.2 + 1.3 * bulge[0], top + 7.2 + 1.3 * bulge[1]]
			var side := (foot[1] - foot[0]).normalized()
			var face := Vector2(side.y, -side.x)
			if face.dot(out) < 0.0:
				face = -face
			_quad(Vector3(foot[0].x, top, foot[0].y), Vector3(foot[1].x, top, foot[1].y), Vector3(foot[1].x, tops[1], foot[1].y),
					Vector3(foot[0].x, tops[0], foot[0].y), Vector3(face.x, 0.0, face.y), TQ_RED_FRAME.lightened(0.06 if k % 4 in [1, 2] else 0.0))
			var p0 := a.lerp(b, float(k) / (waves * 4)) - out
			var p1 := a.lerp(b, float(k + 1) / (waves * 4)) - out
			_quad(Vector3(p0.x, top + 5.0, p0.y), Vector3(p1.x, top + 5.0, p1.y), Vector3(p1.x, tops[1], p1.y), Vector3(p0.x, tops[0], p0.y),
					Vector3(-out.x, 0.0, -out.y), TQ_RED_FRAME.darkened(0.12))
			_quad(Vector3(foot[0].x, tops[0], foot[0].y), Vector3(foot[1].x, tops[1], foot[1].y), Vector3(p1.x, tops[1], p1.y),
					Vector3(p0.x, tops[0], p0.y), Vector3.UP, TQ_RED_FRAME.lightened(0.1))
	_tq_roof_garden([95.0, 112.0, 70.0, 95.0], top + 5.0, 14, 21.0)
	var at := _tq_ring(TQ_RED)[2]
	kit_aviation([Vector3(at.x, top + 9.0, at.y)])


## The pale stone tower: a grid of stone, planted terraces, a tall open frame at the top and a
## dark plant box on a flat roof.
func _tq_grey(g: float) -> void:
	var look := {"wall": Color("#8f887c"), "frame": TQ_STONE, "glass": Color("#8b979c"), "bay": 3.8, "win": 2.4,
			"wide": 0.78, "slab": 0.55, "proud": 1.1, "pier": 0.5, "use": Use.FLAT, "foot": 5.0}
	var top := _tq_block(TQ_GREY, g, 23, 3.35, look)
	var ring := _tq_ring(TQ_GREY)
	_collide(ring)
	_prism(_ring_out(ring, 1.1), top + 3.4, top + 4.3, TQ_STONE.lightened(0.05), TQ_CONCRETE, M_STONE)
	_prism(_ring_out(ring, -1.4), top, top + 3.4, TQ_GLASS_DARK, Color(0, 0, 0, 0), M_STONE)
	_tq_sides(TQ_GREY, func(_side: int, width: float) -> void:
		var n := roundi(width / 3.8)
		for k in n + 1:
			var u := clampf(k * width / n, 0.3, width - 0.3)
			_kbox(u - 0.3, u + 0.3, 0.2, 0.8, top, top + 3.4, TQ_STONE)
		# Creepers on the lowest eight terraces, in runs of two or three bays, thicker low down.
		var bays := floori(width / 2.4)
		for f in 8:
			var k := floori(3.0 * _hash01(f * 1.7, width))
			while k + 1 < bays:
				var run := mini(2 + floori(2.0 * _hash01(k + f * 3.1, width)), bays - k)
				if _hash01(k * 2.3 + f, width + 1.0) < 0.62 - 0.05 * f:
					kit_proud_block(k * width / bays + 0.2, (k + run) * width / bays - 0.2, 1.32, g + 5.0 + f * 3.35, g + 5.75 + f * 3.35, TQ_BED, 1)
				k += run + 1)
	_tq_box(137.5, 147.5, 84.5, 95.5, top + 4.3, top + 9.0, Color("#5a5650"), Color("#6b675f"))
	_tq_box(138.3, 146.7, 85.3, 94.7, top + 9.0, top + 9.08, Color("#4b4843"), Color("#4b4843"))
	var at := _tq_ring(TQ_GREY)[0]
	kit_aviation([Vector3(at.x, top + 4.7, at.y)])


# --- the houses ---------------------------------------------------------------------------------

## One of the two offices on Towarowa: a dark frame round glass, an arcade at the foot, two
## storeys less at the Srebrna end with a garden on it, a translucent screen round the roof and
## solar panels inside it.
func _tq_duo(r: Array, g: float, crown: Color, frame: Color) -> void:
	var main := [r[0], float(r[1]) - 12.0, r[2], r[3]]
	var look := {"wall": frame.darkened(0.3), "frame": frame, "glass": Color("#93a0a2"), "bay": 4.1, "win": 2.85,
			"wide": 0.88, "slab": 0.5, "proud": 0.8, "pier": 0.42, "use": Use.OFFICE, "foot": 4.8}
	var low := _tq_block(r, g, 5, 3.75, look)
	_collide(_tq_ring(r))
	var upper := look.duplicate()
	upper["foot"] = 0.0
	upper["on_top"] = true
	var top := _tq_block(main, low, 3, 3.75, upper)
	# The terrace: pale paving, round beds, a hedge at the edge.
	_tq_axes()
	_mode = M_STONE
	_cap(_tq_ring([main[1], r[1], r[2], r[3]]), low + 0.05, Color("#e4e0d6"))
	_tq_slab(_tq_ring([main[1], r[1], r[2], r[3]]), low + 0.9, 0.9, 0.05, TQ_BED, TQ_BED)
	for k in 9:
		_tq_bush(float(main[1]) + 2.5 + 7.0 * _hash01(k, 2.2), lerpf(float(r[2]) + 2.5, float(r[3]) - 2.5, (k + 0.5) / 9.0), low, 1.5,
				3.6 if k % 3 == 1 else 1.0, TQ_PINE if k % 3 == 1 else TQ_GREEN)
	# A planted ledge under the roof screen, then the screen and the panels.
	var screen := [float(main[0]) + 1.4, float(main[1]) - 1.4, float(main[2]) + 1.4, float(main[3]) - 1.4]
	_mode = M_STONE
	_cap(_tq_ring(main), top + 0.02, TQ_GREEN)
	_tq_roof(_tq_ring(screen), top + 0.1, Color("#9a9b98"), 3.6, crown)
	var n := 11
	for k in n:
		var s := lerpf(float(screen[0]) + 2.5, float(screen[1]) - 2.5, (k + 0.5) / n)
		for half in 2:
			var t0 := lerpf(float(screen[2]) + 1.6, float(screen[3]) - 1.6, half * 0.52)
			var t1 := lerpf(float(screen[2]) + 1.6, float(screen[3]) - 1.6, half * 0.52 + 0.46)
			if (k + half) % 5 == 3:
				_tq_box(s - 1.3, s + 1.3, t0 + 1.0, t1 - 2.0, top + 0.1, top + 2.6, Color("#b8bab8"))
			else:
				_tq_box(s - 1.45, s + 1.45, t0, t1, top + 2.3, top + 2.45, Color("#34465c"), Color("#3d5470"))


## Apartamenty Wronia: seven floors of white terraces overgrown with planting, and six round
## white drums (the penthouses' winter gardens) in a row on the roof, lit from inside at night.
func _tq_wronia(g: float) -> void:
	var look := {"wall": Color("#b9b2a6"), "frame": TQ_WHITE, "glass": Color("#93a4a8"), "bay": 4.5, "win": 2.65,
			"wide": 0.8, "slab": 0.75, "proud": 1.9, "planted": TQ_CONCRETE, "use": Use.FLAT, "foot": 4.2}
	var top := _tq_block(TQ_WRONIA, g, 6, 3.55, look)
	_collide(_tq_ring(TQ_WRONIA))
	_tq_sides(TQ_WRONIA, func(side: int, width: float) -> void:
		var n := roundi(width / 9.0)
		for f in 7:
			var y := g + 4.2 + f * 3.55
			for k in n:
				# Planted stretches and bare ones trade places floor by floor, more planted than bare.
				if (k + 2 * f + side) % 5 < 3:
					var u := (k + 0.5) * width / n
					kit_proud_block(u - width / n * 0.42, u + width / n * 0.42, 1.7, y, y + 0.6, TQ_GREEN.darkened(0.08 * float((k + f) % 3)), 1)
			if f < 6:
				for k in n + 1:
					var u := clampf(k * width / n, 0.3, width - 0.3)
					_kbox(u - 0.24, u + 0.24, 1.4, 1.8, y, y + 2.8, TQ_WHITE))
	_tq_roof(_tq_ring(TQ_WRONIA), top, Color("#a3a07c"), 0.5, TQ_WHITE)
	for k in 6:
		_tq_axes()
		var c := _w(lerpf(97.0, 148.0, k / 5.0), 145.0)
		_prism(_circle(c, 3.0, 12), top, top + 4.0, Color("#e6c79a"), Color("#e4e1da"), M_LAMP, M_STONE)
		for slat in 3:
			_prism(_circle(c, 3.3, 12), top + 0.1 + slat * 1.4, top + 1.05 + slat * 1.4, Color("#ece9e2"), Color("#e4e1da"), M_STONE, M_STONE)
	_tq_box(117.0, 128.0, 131.0, 136.0, top, top + 2.2, TQ_CONCRETE)
	# A meadow in patches over the pale gravel.
	for bed: Array in [[93.0, 104.0, 128.0, 137.0], [106.0, 115.0, 129.0, 139.5], [130.0, 141.0, 128.0, 136.5], [143.0, 152.0, 130.0, 139.0],
			[93.0, 108.0, 151.0, 158.0], [112.0, 128.0, 152.0, 158.0], [133.0, 151.0, 151.0, 157.5]]:
		_tq_box(bed[0], bed[1], bed[2], bed[3], top, top + 0.18, TQ_GREEN, TQ_GREEN if int(bed[0]) % 2 == 1 else TQ_BED.lightened(0.08))
	_tq_roof_garden([94.0, 151.0, 129.0, 139.0], top, 14, 31.0)
	_tq_roof_garden([94.0, 151.0, 151.0, 157.0], top, 12, 37.0)


const TQ_FLATS_LOOK := {"wall": Color("#85807a"), "frame": TQ_WHITE, "glass": Color("#7f8e92"), "bay": 3.7, "win": 2.1,
		"wide": 0.88, "slab": 1.0, "proud": 0.85, "use": Use.FLAT, "foot": 0.0}


## [s0, s1, t0, t1, floors, green roof]
const TQ_FLATS_PARTS := [
	[196.0, 218.0, 87.0, 118.0, 13, false], [173.0, 184.0, 84.0, 112.0, 6, true], [184.0, 196.0, 84.0, 112.0, 8, true],
	[218.0, 232.0, 88.0, 119.0, 7, true], [232.0, 243.0, 92.0, 119.0, 5, true],
]


## The stepped flats by Srebrna: white bands of balconies, a tower of thirteen floors between two
## arms that go down in planted terraces, green ceramic between the windows of the lowest floors.
func _tq_flats(g: float) -> void:
	var storey := 3.25
	_tq_stepped(TQ_FLATS_PARTS, g, storey, TQ_FLATS_LOOK)
	for p: Array in TQ_FLATS_PARTS:
		var top := g + int(p[4]) * storey
		var ring := _tq_ring(p)
		_collide(ring)
		if p[5]:
			_tq_roof(_ring_out(ring, -0.1), top, TQ_GREEN, 0.9, TQ_WHITE)
			_tq_box(float(p[0]) + 2.5, float(p[1]) - 2.5, float(p[2]) + 9.0, float(p[2]) + 13.0, top, top + 0.35, TQ_CONCRETE)
		else:
			_tq_roof(_ring_out(ring, -0.1), top, TQ_CONCRETE, 1.1, TQ_WHITE)
			_tq_box(199.0, 210.0, 91.0, 103.0, top, top + 3.2, TQ_WHITE, TQ_CONCRETE)
			_tq_box(201.0, 215.0, 105.0, 115.0, top, top + 2.2, TQ_WHITE, TQ_GREEN)
	for ring in _tq_union(TQ_FLATS_PARTS):
		_tq_fronts(ring, func(_side: int, width: float) -> void:
			for k in roundi(width / 7.4):
				var u := (k + 0.5) * 7.4 - 1.8
				if u + 0.5 < width:
					_kquad(u - 0.45, u + 0.45, g + 0.3, g + storey * 3.0 - 1.0, 0.09, Color("#3f7a5f")))


## Gutenberga's volumes [s0, s1, t0, t1, floors, crown height, arcade].
const TQ_GUT_PARTS := [
	[177.0, 204.0, 187.0, 205.0, 16, 6.6],
	[171.0, 193.0, 154.0, 177.0, 13, 4.4],
	[222.0, 240.0, 158.0, 192.0, 8, 0.0],
	[204.0, 243.0, 192.0, 205.0, 5, 0.0],
	[193.0, 222.0, 150.0, 165.0, 5, 0.0],
]


## Apartamenty Gutenberga: two towers in bands of pale terrazzo with tall copper-framed windows
## climbing round them, copper crowns pleated like a curtain, and lower wings round a court.
func _tq_gutenberga(g: float) -> void:
	var storey := 3.3
	var look := TQ_FLATS_LOOK.duplicate()
	look["frame"] = Color("#efeae0")
	look["wall"] = Color("#8c7d6c")
	look["bay"] = 4.0
	look["proud"] = 0.95
	look["foot"] = 4.6
	_tq_stepped(TQ_GUT_PARTS, g, storey, look)
	for i in TQ_GUT_PARTS.size():
		var p: Array = TQ_GUT_PARTS[i]
		var floors: int = p[4]
		var top := g + 4.6 + floors * storey
		var ring := _ring_out(_tq_ring(p), -0.1)
		_collide(ring)
		_tq_sides(p, func(side: int, width: float) -> void:
			# Two storeys of glass in a copper frame, a step round the tower at a time.
			for column: Array in [[1, 0.72, 0.87], [2, 0.42, 0.28]]:
				for f in range(int(column[0]), floors - 1, 3):
					var u := width * float(column[1 + (f / 3 + side) % 2])
					var y := g + 4.6 + f * storey
					kit_proud_block(u - 1.35, u + 1.35, 1.05, y - 0.4, y + 2.0 * storey - 0.9, TQ_COPPER, 1)
					_kquad(u - 0.95, u + 0.95, y + 0.1, y + 2.0 * storey - 1.4, 1.11, TQ_GLASS, _lit(u, y)))
		var crown: float = p[5]
		if crown > 0.0:
			_tq_roof(ring, top, TQ_GREEN, 0.5, Color("#efeae0"))
			# The copper stands above the roof in it, folded like a curtain.
			_tq_curtain(_ring_out(ring, -1.2), top, top + crown, 1.7, 0.45)
			_cap(_ring_out(ring, -1.5), top + crown - 1.3, TQ_CONCRETE)
			_tq_box(float(p[0]) + 6.0, float(p[1]) - 6.0, float(p[2]) + 5.0, float(p[3]) - 5.0, top + crown - 1.3, top + crown + 0.9, TQ_WHITE, TQ_CONCRETE)
		else:
			_tq_roof(ring, top, TQ_GREEN, 0.9, Color("#efeae0"))
			var s0: float = p[0]
			var t0: float = p[2]
			for k in 3:
				_tq_box(s0 + 3.0 + 4.0 * k, s0 + 5.4 + 4.0 * k, t0 + 4.0 + 2.5 * (k % 2), t0 + 7.0 + 2.5 * (k % 2), top, top + 0.7, TQ_WHITE)
			_tq_roof_garden([s0 + 1.5, float(p[1]) - 1.5, t0 + 1.5, float(p[3]) - 1.5], top, 8, 41.0 + i)


## The Office House: white slab edges between big panes of teal glass, two wings and a recessed
## middle, two round slatted stair towers in the notches, a ledge with a deck over Pańska and a
## roof garden round the white slatted plant.
func _tq_office_house(g: float) -> void:
	var storey := 3.7
	var parts := [[2.0, 8.5, 118.5, 184.4, 7], [8.5, 29.4, 118.5, 184.4, 8], [29.4, 48.5, 132.0, 172.0, 8], [48.5, 70.7, 123.0, 179.7, 8]]
	_tq_stepped(parts, g, storey, {"wall": Color("#39474c"), "frame": TQ_WHITE, "glass": Color("#5f8f9c"), "bay": 4.4, "win": 3.1,
			"wide": 0.93, "slab": 0.5, "proud": 0.95, "use": Use.OFFICE, "foot": 4.3})
	for ring in _tq_union(parts):
		_collide(ring)
	var top := g + 4.3 + 8 * storey
	var ledge := top - storey
	_mode = M_STONE
	_cap(_tq_ring([2.0, 8.4, 118.5, 184.4]), ledge + 0.04, Color("#c9a981"))
	_tq_box(2.0, 3.4, 119.0, 184.0, ledge, ledge + 0.8, TQ_BED, TQ_GREEN)
	for ring in _tq_union(parts.slice(1)):
		_tq_roof(_ring_out(ring, -0.1), top, Color("#a6a7a2"), 0.7, TQ_WHITE)
	for bed: Array in [[9.4, 15.0, 119.5, 183.5], [17.0, 19.0, 122.0, 134.0], [20.5, 22.5, 124.0, 138.0], [24.0, 26.0, 122.0, 134.0],
			[17.0, 19.0, 137.0, 149.0], [24.0, 26.0, 137.0, 149.0], [50.0, 52.0, 126.0, 138.0], [54.0, 56.0, 126.0, 142.0], [58.0, 60.0, 126.0, 138.0],
			[62.0, 64.0, 128.0, 144.0], [50.0, 52.0, 163.0, 177.0], [54.0, 56.0, 165.0, 177.0], [58.0, 60.0, 163.0, 177.0], [67.0, 69.6, 124.0, 179.0],
			[31.0, 45.0, 133.5, 136.0], [33.0, 43.0, 139.0, 141.0]]:
		_tq_box(bed[0], bed[1], bed[2], bed[3], top, top + 0.55, TQ_WHITE, TQ_GREEN)
	# The plant behind white slats: an L over both wings.
	for box: Array in [[17.0, 28.0, 152.0, 180.0], [28.0, 60.0, 148.0, 160.0]]:
		_tq_box(box[0], box[1], box[2], box[3], top, top + 3.4, TQ_WHITE.lightened(0.04), Color("#a9aaa6"))
	for k in 6:
		var at := [[19.0, 154.0], [23.0, 165.0], [20.0, 173.0], [33.0, 151.0], [43.0, 153.5], [53.0, 151.0]][k] as Array
		_tq_box(at[0], float(at[0]) + 3.2, at[1], float(at[1]) + 3.6, top + 3.4, top + 4.6, TQ_WHITE, TQ_CONCRETE)
	_tq_axes()
	_mullions(_tq_ring([17.0, 28.0, 160.0, 180.0]), top + 0.2, top + 3.3, 1.2, 0.1, TQ_ALU.darkened(0.12))
	for t: float in [134.6, 169.6]:
		_tq_axes()
		var c := _w(45.3, t)
		_prism(_circle(c, 1.7, 10), g, top + 2.0, TQ_ALU, TQ_WHITE, M_STONE, M_STONE)
		_mullions(_circle(c, 1.72, 10), g, top + 2.0, 0.55, 0.12, TQ_ALU.darkened(0.25))


## The garden gallery behind the Office House: a white deck on round columns, a roof over it
## pierced by round openings, a court in the middle, and a red spiral stair in a slatted drum.
func _tq_pergola(g: float) -> void:
	var r := TQ_PERGOLA
	var hole := [50.0, 61.2, 186.5, 204.5]
	var deck := g + 4.8
	var roof := g + 9.0
	_tq_axes()
	for y: float in [deck, roof]:
		var ring := _tq_ring(r)
		var inner := _tq_ring(hole)
		_prism(ring, y - 0.8, y, TQ_WHITE.lightened(0.05), Color(0, 0, 0, 0), M_STONE)
		_mode = M_STONE
		_strip(inner, ring, y, TQ_CONCRETE if y == deck else Color("#8a7a5e"))
		_strip(inner, ring, y - 0.8, TQ_WHITE.darkened(0.1), true)
		for i in 4:
			_wall(inner[i], inner[(i + 1) % 4], y - 0.8, y, -_out(inner, inner[i], inner[(i + 1) % 4]), TQ_WHITE)
	# Round openings in the roof, a pale rim and the garden's shade in each.
	for s: float in [47.2, 64.0]:
		for k in 8:
			_tq_round_light(s, 183.6 + 4.6 * k, roof)
	for s: float in [51.5, 55.7, 59.9]:
		_tq_round_light(s, 183.6, roof)
		_tq_round_light(s, 207.4, roof)
	_tq_round_light(51.5, 212.0, roof)
	_tq_round_light(51.5, 216.4, roof)
	for s: float in [45.6, 65.6]:
		for k in 8:
			var t := 181.6 + 5.2 * k
			_tq_axes()
			_prism(_circle(_w(s, t), 0.42, 6), g, deck - 0.8, TQ_WHITE, Color(0, 0, 0, 0), M_STONE)
			_tq_box(s - 0.32, s + 0.32, t - 0.32, t + 0.32, deck, roof - 0.8, TQ_WHITE)
	for k in 3:
		_tq_box(50.4 + 5.0 * k, 51.04 + 5.0 * k, 218.0, 218.64, g, roof - 0.8, TQ_WHITE)
	for edge: Array in [[45.0, 45.9, 182.5, 217.0], [65.3, 66.2, 182.5, 217.0], [47.0, 64.0, 217.8, 218.7]]:
		_tq_box(edge[0], edge[1], edge[2], edge[3], deck, deck + 0.9, TQ_BED, TQ_GREEN)
	# The glazed café under the deck and the drum with the stair.
	_tq_box(49.0, 60.0, 206.5, 214.0, g, deck - 0.8, Color("#ffe3b4"), Color(0, 0, 0, 0), M_PAVILION)
	_tq_axes()
	var c := _w(59.4, 212.4)
	_prism(_circle(c, 2.6, 12), g, roof + 2.2, Color("#b5403a"), Color("#8f322e"), M_STONE, M_STONE)
	_mullions(_circle(c, 4.1, 16), roof, roof + 3.0, 0.8, 0.16, TQ_WHITE)
	var rim := _circle(c, 4.2, 16)
	_prism(rim, roof + 2.8, roof + 3.1, TQ_WHITE, Color(0, 0, 0, 0), M_STONE)
	_mode = M_STONE
	_strip(_circle(c, 3.8, 16), rim, roof + 3.1, TQ_WHITE)
	_collide(_tq_ring([49.0, 62.0, 206.5, 216.0]))
	_collide(_circle(_w(55.0, 192.0), 1.6, 5))
	_collide(_circle(_w(57.5, 199.0), 1.8, 5))
	_tq_bush(55.0, 192.0, g + 0.2, 1.6, 3.4, TQ_GREEN)
	_tq_bush(57.5, 199.0, g + 0.2, 1.8, 4.0, TQ_BED)


## One round opening in the gallery's roof.
func _tq_round_light(s: float, t: float, y: float) -> void:
	_tq_axes()
	var c := _w(s, t)
	_prism(_circle(c, 1.75, 10), y, y + 0.35, TQ_WHITE.lightened(0.05), Color("#6f8f8f"), M_STONE, M_STONE)


## The court house's volumes as mapped (its blocks stand on the site already), [s0, s1, t0, t1, floors].
const TQ_COURT_PARTS := [
	[198.7, 224.0, 229.0, 245.8, 8], [173.4, 193.1, 245.8, 270.4, 8], [173.4, 193.4, 284.2, 298.1, 8], [176.5, 198.7, 229.0, 245.8, 4],
	[224.0, 239.7, 233.0, 250.9, 4], [221.1, 239.7, 250.9, 276.9, 5], [223.9, 228.8, 276.9, 284.1, 4], [193.4, 228.9, 284.1, 302.4, 4],
]


## The flats round a court by Miedziana: warm beige bands, balconies behind white mesh, planted
## terraces on every step, and a flat canopy with a round opening over the gate from the park.
func _tq_court_house(g: float) -> void:
	var look := TQ_FLATS_LOOK.duplicate()
	var beige := Color("#ddd2c0")
	look["frame"] = beige
	look["wall"] = Color("#857868")
	look["bay"] = 4.2
	look["slab"] = 1.05
	look["proud"] = 0.95
	look["foot"] = 4.3
	_tq_stepped(TQ_COURT_PARTS, g, 3.3, look)
	for i in TQ_COURT_PARTS.size():
		var p: Array = TQ_COURT_PARTS[i]
		var top := g + 4.3 + int(p[4]) * 3.3
		_collide(_tq_ring(p))
		_tq_roof(_ring_out(_tq_ring(p), -0.1), top, Color("#cbbfa9"), 0.8, beige)
		if float(p[1]) - float(p[0]) < 8.0:
			continue
		# Roof gardens cut up by pale screens, a hut in the middle.
		var s0: float = p[0]
		var s1: float = p[1]
		var t0: float = p[2]
		var t1: float = p[3]
		_tq_box(s0 + 1.0, s1 - 1.0, t0 + 1.0, t0 + 3.2, top, top + 0.75, TQ_WHITE, TQ_GREEN)
		_tq_box(s0 + 1.0, s1 - 1.0, t1 - 3.2, t1 - 1.0, top, top + 0.75, TQ_WHITE, TQ_BED)
		_tq_box(lerpf(s0, s1, 0.3), lerpf(s0, s1, 0.7), lerpf(t0, t1, 0.36), lerpf(t0, t1, 0.64), top, top + 2.6, beige.lightened(0.1), TQ_CONCRETE)
		for x: float in [0.18, 0.82]:
			var s := lerpf(s0, s1, x)
			_tq_box(s - 0.12, s + 0.12, t0 + 3.2, t1 - 3.2, top, top + 1.6, beige)
	# The gate's canopy, its round opening with the pool's sky in it, and the court.
	_tq_box(173.6, 192.0, 271.8, 282.8, g + 3.7, g + 4.4, beige.lightened(0.08), TQ_GREEN)
	_tq_axes()
	_prism(_circle(_w(181.0, 277.3), 3.6, 14), g + 4.4, g + 4.6, beige, Color("#5e7f8a"), M_STONE, M_STONE)
	for s: float in [174.6, 186.0]:
		for t: float in [272.8, 281.8]:
			_tq_axes()
			_prism(_circle(_w(s, t), 0.4, 6), g, g + 3.7, beige, Color(0, 0, 0, 0), M_STONE)
	_no_roof = true
	_tq_sheet(_tq_blob([Vector2(197, 250), Vector2(217, 249), Vector2(218, 279), Vector2(198, 280)]), 0.24, TQ_LAWN)
	_tq_beds([[198.0, 217.0, 250.0, 255.0], [198.0, 217.0, 273.0, 279.0]], 12)
	_no_roof = false


## A copper wall folded like a curtain round `ring`, folds `step` wide and `deep` out, both faces.
func _tq_curtain(ring: PackedVector2Array, y0: float, y1: float, step: float, deep: float) -> void:
	_mode = M_STONE
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var n := maxi(2, roundi(a.distance_to(b) / step)) * 2
		for k in n:
			var p0 := a.lerp(b, float(k) / n) + out * (deep if k % 2 == 1 else 0.0)
			var p1 := a.lerp(b, float(k + 1) / n) + out * (deep if k % 2 == 0 else 0.0)
			var side := (p1 - p0).normalized()
			var face := Vector2(side.y, -side.x)
			if face.dot(out) < 0.0:
				face = -face
			_wall(p0, p1, y0, y1, face, TQ_COPPER.lightened(0.1 if k % 2 == 0 else 0.0))
			_wall(p0, p1, y1 - 1.4, y1, -face, TQ_COPPER.darkened(0.2))


# --- the ground ---------------------------------------------------------------------------------

## A flat shape on the ground, following the terrain: `pts` is its outline in the grid. Cut in
## 6 m cells, and a cell the terrain bends in is cut again (down to 1.5 m), or the paving under
## it shows through in patches.
func _tq_sheet(pts: PackedVector2Array, dy: float, col: Color) -> void:
	_tq_axes()
	_mode = M_STONE
	var box := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		box = box.expand(p)
	for i in range(floori(box.position.x / 6.0), ceili(box.end.x / 6.0)):
		for j in range(floori(box.position.y / 6.0), ceili(box.end.y / 6.0)):
			_tq_sheet_cell(pts, Vector2(i, j) * 6.0, 6.0, dy, col)


func _tq_height(p: Vector2) -> float:
	var w := _wl(p)
	return map.terrain_height(w.x, w.y)


func _tq_sheet_cell(pts: PackedVector2Array, o: Vector2, cell: float, dy: float, col: Color) -> void:
	var square := PackedVector2Array([o, o + Vector2(cell, 0.0), o + Vector2(cell, cell), o + Vector2(0.0, cell)])
	var pieces := Geometry2D.intersect_polygons(pts, square)
	if pieces.is_empty():
		return
	if cell > 1.6:
		var h00 := _tq_height(square[0])
		var h10 := _tq_height(square[1])
		var h11 := _tq_height(square[2])
		var h01 := _tq_height(square[3])
		var worst := 0.0
		for at: Vector2 in [Vector2(0.5, 0.5), Vector2(0.5, 0.0), Vector2(1.0, 0.5), Vector2(0.5, 1.0), Vector2(0.0, 0.5), Vector2(0.25, 0.25), Vector2(0.75, 0.75)]:
			worst = maxf(worst, absf(_tq_height(o + at * cell) - lerpf(lerpf(h00, h10, at.x), lerpf(h01, h11, at.x), at.y)))
		if worst > 0.02:
			var half := cell * 0.5
			for d: Vector2 in [Vector2.ZERO, Vector2(half, 0.0), Vector2(half, half), Vector2(0.0, half)]:
				_tq_sheet_cell(pts, o + d, half, dy, col)
			return
	for piece in pieces:
		var idx := Geometry2D.triangulate_polygon(piece)
		for k in range(0, idx.size() - 2, 3):
			var q: Array[Vector3] = []
			for m in 3:
				var w := _wl(piece[idx[k + m]])
				q.append(Vector3(w.x, map.terrain_height(w.x, w.y) + dy, w.y))
			_tri(q[0], q[1], q[2], Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


func _tq_rect_points(r: Array) -> PackedVector2Array:
	return PackedVector2Array([Vector2(r[0], r[2]), Vector2(r[1], r[2]), Vector2(r[1], r[3]), Vector2(r[0], r[3])])


## A soft-edged shape through `pts` (a closed curve), for lawns, beds and pools.
func _tq_blob(pts: Array, steps := 4) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n:
		var p0: Vector2 = pts[(i + n - 1) % n]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[(i + 1) % n]
		var p3: Vector2 = pts[(i + 2) % n]
		for k in steps:
			out.append(p1.cubic_interpolate(p2, p0, p3, float(k) / steps))
	return out


func _tq_circle(at: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 16:
		out.append(at + Vector2.from_angle(TAU * k / 16.0) * r)
	return out


## A winding path: a strip `width` wide along the smooth line through `pts`.
func _tq_path(pts: Array, width: float, dy: float, col: Color) -> void:
	_tq_axes()
	_mode = M_STONE
	var line: Array[Vector2] = []
	for i in pts.size() - 1:
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p3: Vector2 = pts[mini(i + 2, pts.size() - 1)]
		var n := maxi(4, ceili((pts[i] as Vector2).distance_to(pts[i + 1]) / 3.0))
		for k in n:
			line.append((pts[i] as Vector2).cubic_interpolate(pts[i + 1], p0, p3, float(k) / n))
	line.append(pts[-1])
	var last_l := Vector3.ZERO
	var last_r := Vector3.ZERO
	for i in line.size():
		var d := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-d.y, d.x) * width * 0.5
		var a := _wl(line[i] + side)
		var b := _wl(line[i] - side)
		var l := Vector3(a.x, map.terrain_height(a.x, a.y) + dy, a.y)
		var r := Vector3(b.x, map.terrain_height(b.x, b.y) + dy, b.y)
		if i > 0:
			_quad(last_l, last_r, r, l, Vector3.UP, col)
		last_l = l
		last_r = r


## The base paving between the houses (laid along Towarowa, as the street is), the red brick
## walking streets on the grid and the green towards Towarowa.
func _tq_streets() -> void:
	_no_roof = true
	_mode = M_STONE
	_o = TQ_O
	_a = TQ_ROAD_U
	_b = TQ_ROAD_V
	for r: Array in [[0.0, 260.0, 0.0, 100.0], [88.0, 292.0, 100.0, 222.0], [122.0, 211.0, 222.0, 280.0], [122.0, 215.0, 280.0, 314.0],
			[0.0, 8.0, 100.0, 312.0]]:
		_tq_ground(r, 0.15, TQ_PALE_PAVING)
	_tq_axes()
	# Nowa Wronia, and the lanes that cross it: to Towarowa past the towers, and along the park.
	_tq_sheet(PackedVector2Array([Vector2(0, 98), Vector2(72, 98), Vector2(78, 104), Vector2(170, 104), Vector2(172, 121), Vector2(248, 121),
			Vector2(248, 139), Vector2(170, 139), Vector2(164, 124), Vector2(76, 124), Vector2(70, 116), Vector2(0, 109)]), 0.22, TQ_BRICK)
	_tq_sheet(PackedVector2Array([Vector2(161, 40), Vector2(171, 41), Vector2(171, 104), Vector2(161, 104)]), 0.22, TQ_BRICK)
	_tq_sheet(PackedVector2Array([Vector2(81, 50), Vector2(89, 50), Vector2(89, 104), Vector2(81, 104)]), 0.22, TQ_BRICK)
	_tq_sheet(PackedVector2Array([Vector2(157, 124), Vector2(164, 124), Vector2(170, 139), Vector2(170, 176), Vector2(172.6, 180), Vector2(172.6, 312),
			Vector2(167.4, 312), Vector2(167.4, 176), Vector2(157, 164)]), 0.22, TQ_BRICK)
	# Lawns between the houses: at the white tower's foot, before the garden gallery, along Srebrna.
	_tq_sheet(_tq_blob([Vector2(36, 85), Vector2(55, 84.5), Vector2(72, 86), Vector2(72, 96), Vector2(54, 97), Vector2(37, 96)]), 0.26, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(73.5, 128), Vector2(86, 127), Vector2(87, 158), Vector2(85.5, 190), Vector2(87, 214), Vector2(74, 214), Vector2(73, 170)]), 0.26, TQ_LAWN)
	_tq_path([Vector2(84, 124), Vector2(78, 140), Vector2(82, 160), Vector2(77, 180), Vector2(82, 200), Vector2(80, 220)], 2.6, 0.33, TQ_SAND)
	_tq_sheet(PackedVector2Array([Vector2(245, 84), Vector2(251, 84), Vector2(251, 119), Vector2(245, 119)]), 0.26, TQ_LAWN)
	_tq_sheet(PackedVector2Array([Vector2(245, 141), Vector2(251, 141), Vector2(251, 300), Vector2(242, 300), Vector2(242, 226), Vector2(245, 224)]), 0.26, TQ_LAWN)
	# The last corner of the building site by Miedziana: a small green against the neighbours' wall.
	_tq_sheet(PackedVector2Array([Vector2(253, 273), Vector2(276, 273), Vector2(276, 304), Vector2(253, 304)]), 0.26, TQ_LAWN)
	_tq_beds([[270.0, 275.0, 275.0, 302.0]], 9)
	# The green by Towarowa, with a winding path and flowers.
	_tq_sheet(_tq_blob([Vector2(39, 14), Vector2(66, 19), Vector2(94, 23), Vector2(95, 46), Vector2(80, 48), Vector2(60, 46), Vector2(40, 47)]),
			0.26, TQ_LAWN)
	_tq_path([Vector2(36, 34), Vector2(47, 30), Vector2(56, 34), Vector2(66, 25), Vector2(78, 34), Vector2(92, 38)], 2.6, 0.33, TQ_SAND)
	_tq_sheet(_tq_blob([Vector2(44, 40), Vector2(56, 40), Vector2(58, 45), Vector2(44, 45)]), 0.31, TQ_BED)
	_tq_sheet(_tq_blob([Vector2(70, 21), Vector2(86, 24), Vector2(88, 30), Vector2(74, 28)]), 0.31, TQ_BED)
	_tq_beds([[45.0, 57.0, 40.5, 44.5], [72.0, 86.0, 23.0, 28.0], [120.0, 128.0, 68.0, 100.0], [34.0, 40.0, 62.0, 92.0]], 11)
	# The garden between the terraces and the hall, and Gutenberga's court.
	_tq_sheet(_tq_blob([Vector2(92, 164), Vector2(120, 163.5), Vector2(152, 164), Vector2(153, 175), Vector2(122, 176), Vector2(92, 175)]), 0.26, TQ_LAWN)
	_tq_beds([[93.0, 152.0, 164.5, 168.0]], 18)
	_tq_sheet(_tq_blob([Vector2(21, 188), Vector2(42, 187), Vector2(42.5, 217), Vector2(20, 216)]), 0.26, TQ_LAWN)
	_tq_path([Vector2(18, 198), Vector2(28, 203), Vector2(36, 196), Vector2(43, 198)], 2.2, 0.33, TQ_SAND)
	_tq_beds([[21.0, 41.0, 188.0, 194.0], [24.0, 41.0, 207.0, 215.0]], 12)
	_tq_sheet(_tq_blob([Vector2(196, 169), Vector2(219, 169), Vector2(219, 189), Vector2(207, 189), Vector2(206, 184), Vector2(196, 184)]), 0.26, TQ_LAWN)
	_no_roof = false


## Shrubs and flowers scattered over beds [s0, s1, t0, t1], `each` in every one.
func _tq_beds(beds: Array, each: int) -> void:
	var tones := [TQ_BED, TQ_GREEN.darkened(0.1), Color("#c98fb0"), TQ_BED.lightened(0.1), Color("#9a86bd"), Color("#5f8650"), Color("#e3d7c6")]
	for i in beds.size():
		var b: Array = beds[i]
		for k in each:
			var s := lerpf(b[0], b[1], _hash01(k * 1.3 + i, 2.9 + float(b[2])))
			var t := lerpf(b[2], b[3], _hash01(k * 2.7 + i, 7.7 + float(b[0])))
			_tq_axes()
			var at := _w(s, t)
			var r := 0.8 + 0.7 * _hash01(k, s)
			_tq_bush(s, t, map.terrain_height(at.x, at.y) + 0.2, r, 0.8 + 0.5 * _hash01(t, k), tones[(k + i) % tones.size()])
			_collide(_circle(at, r, 5))


## Ground over a rect of the current frame that follows the terrain: 10 m cells, each corner `dy`
## over the ground there. A cell the terrain bends away from by more than 2 cm is cut in four,
## down to 1.25 m, or the brown earth of the building site pokes through (F, 2026-11-16).
func _tq_ground(r: Array, dy: float, col: Color) -> void:
	var nu := maxi(1, ceili((float(r[1]) - float(r[0])) / 10.0))
	var nv := maxi(1, ceili((float(r[3]) - float(r[2])) / 10.0))
	for i in nu:
		for j in nv:
			_tq_cell(lerpf(r[0], r[1], float(i) / nu), lerpf(r[0], r[1], float(i + 1) / nu),
					lerpf(r[2], r[3], float(j) / nv), lerpf(r[2], r[3], float(j + 1) / nv), dy, col, 0)


func _tq_cell(u0: float, u1: float, v0: float, v1: float, dy: float, col: Color, depth: int) -> void:
	var c: Array[Vector2] = [_w(u0, v0), _w(u1, v0), _w(u1, v1), _w(u0, v1)]
	var hs: Array[float] = []
	for p: Vector2 in c:
		hs.append(map.terrain_height(p.x, p.y))
	if depth < 3:
		var worst := 0.0
		for t: Vector2 in [Vector2(0.5, 0.5), Vector2(0.25, 0.25), Vector2(0.75, 0.25), Vector2(0.25, 0.75),
				Vector2(0.75, 0.75), Vector2(0.5, 0.0), Vector2(1.0, 0.5), Vector2(0.5, 1.0), Vector2(0.0, 0.5)]:
			var p := _w(lerpf(u0, u1, t.x), lerpf(v0, v1, t.y))
			var flat := lerpf(lerpf(hs[0], hs[1], t.x), lerpf(hs[3], hs[2], t.x), t.y)
			worst = maxf(worst, absf(map.terrain_height(p.x, p.y) - flat))
		if worst > 0.02:
			var um := (u0 + u1) * 0.5
			var vm := (v0 + v1) * 0.5
			_tq_cell(u0, um, v0, vm, dy, col, depth + 1)
			_tq_cell(um, u1, v0, vm, dy, col, depth + 1)
			_tq_cell(um, u1, vm, v1, dy, col, depth + 1)
			_tq_cell(u0, um, vm, v1, dy, col, depth + 1)
			return
	var q: Array[Vector3] = []
	for k in 4:
		q.append(Vector3(c[k].x, hs[k] + dy, c[k].y))
	_tri(q[0], q[1], q[2], Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	_tri(q[0], q[2], q[3], Vector3.UP, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)


# --- Dom Słowa Polskiego and the park -----------------------------------------------------------

## The printing hall's steel kept over a garden: white trusses over the half towards Srebrna,
## the yellow grid over the half by the Office House, a lawn, a pond and round lamps under them.
func _tq_hall(g: float) -> void:
	var r := TQ_HALL
	var top := g + 12.0
	_no_roof = true
	_tq_sheet(_tq_rect_points([88.0, 166.0, 178.5, 219.0]), 0.23, TQ_CONCRETE)
	_tq_sheet(_tq_blob([Vector2(92, 183), Vector2(118, 182), Vector2(119, 214), Vector2(92, 215)], 5), 0.29, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(124, 182), Vector2(142, 182), Vector2(143, 199), Vector2(139, 215), Vector2(124, 214)], 5), 0.29, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(147, 183), Vector2(163, 183), Vector2(163, 214), Vector2(145, 214)], 5), 0.29, TQ_LAWN)
	_tq_beds([[93.0, 118.0, 184.0, 188.0], [125.0, 142.0, 209.0, 214.0], [148.0, 162.0, 184.0, 192.0]], 9)
	_no_roof = false
	_tq_axes()
	# The pond in its corten rim.
	var c := _w(105.0, 200.0)
	var yp: float = map.terrain_height(c.x, c.y)
	_prism(_circle(c, 4.4, 14), yp, yp + 0.6, TQ_CORTEN, TQ_WATER, M_STONE, M_STONE)
	# Yellow: five deep trusses pitched to a ridge, tied by five purlins.
	var rise := func(t: float) -> float: return top + 2.8 * (1.0 - absf(t - 198.5) / 20.5)
	for i in 5:
		var s := lerpf(89.0, 121.0, i / 4.0)
		for half: Array in [[178.0, 198.38], [198.62, 219.0]]:
			_tq_beam(Vector3(s, rise.call(half[0]), half[0]), Vector3(s, rise.call(half[1]), half[1]), 0.9, TQ_YELLOW)
		_tq_beam(Vector3(s, top - 1.6, 178.0), Vector3(s, top - 1.6, 219.0), 0.6, TQ_YELLOW)
		for j in 6:
			var t0 := lerpf(178.0, 219.0, j / 6.0) + 0.35
			var t1 := lerpf(178.0, 219.0, (j + 1) / 6.0) - 0.35
			var up := j % 2 == 0
			_tq_beam(Vector3(s, top - 1.6 if up else rise.call(t0) - 0.1, t0), Vector3(s, rise.call(t1) - 0.1 if up else top - 1.6, t1),
					0.45, TQ_YELLOW.darkened(0.08))
	for j in 5:
		var t := lerpf(178.6, 218.4, j / 4.0)
		_tq_beam(Vector3(89.0, rise.call(t) + 0.5, t), Vector3(121.0, rise.call(t) + 0.5, t), 0.55, TQ_YELLOW.lightened(0.06))
	# White: portal trusses every 9 m, tied along the edges.
	for i in 6:
		var s := lerpf(124.0, 167.0, i / 5.0)
		_tq_beam(Vector3(s, top, 178.0), Vector3(s, top, 219.0), 0.7, TQ_WHITE)
		_tq_beam(Vector3(s, top - 1.9, 178.0), Vector3(s, top - 1.9, 219.0), 0.56, TQ_WHITE)
		# Diagonals only in the end frames: a pixel or two wide, they would blur the rest.
		for j in (6 if i in [0, 5] else 0):
			var t0 := lerpf(178.0, 219.0, j / 6.0) + 0.35
			var t1 := lerpf(178.0, 219.0, (j + 1) / 6.0) - 0.35
			var up := (i + j) % 2 == 0
			_tq_beam(Vector3(s, top - (1.8 if up else 0.1), t0), Vector3(s, top - (0.1 if up else 1.8), t1), 0.42, TQ_WHITE)
	for t: float in [178.0, 191.6, 205.3, 219.0]:
		_tq_beam(Vector3(124.0, top - 0.9, t), Vector3(167.0, top - 0.9, t), 0.5, TQ_WHITE)
	# The concrete columns, some of them green with creepers.
	for i in 7:
		var s := lerpf(89.0, 167.0, i / 6.0)
		for t: float in [178.0, 219.0]:
			var overgrown := (i + int(t)) % 3 == 0
			var thick := 0.4 if s < 122.0 or s > 160.0 else 0.6
			_tq_box(s - thick, s + thick, t - thick, t + thick, g, top - 0.3, TQ_BED if overgrown else (TQ_YELLOW if s < 122.0 else TQ_CONCRETE))
	# Round lamps hung from the frame: they glow over the grass at night.
	for i in 7:
		for j in 3:
			var s := lerpf(96.0, 163.0, i / 6.0)
			var t := lerpf(186.0, 212.0, j / 2.0)
			var p := _w(s, t)
			_prism(_circle(p, 1.1, 8), top - 4.6, top - 4.4, Color("#ffd79a"), Color("#ffdca6"), M_LAMP, M_LAMP)
			_tq_box(s - 0.04, s + 0.04, t - 0.04, t + 0.04, top - 4.4, top - 1.9, TQ_BRONZE)
	_collide(_tq_ring(r))


## A steel bar between two points given as (s, height, t).
func _tq_beam(a: Vector3, b: Vector3, w: float, col: Color) -> void:
	_tq_axes()
	var pa := _w(a.x, a.z)
	var pb := _w(b.x, b.z)
	_beam(Vector3(pa.x, a.y, pa.y), Vector3(pb.x, b.y, pb.y), w, col)


## Dom Słowa Polskiego's pavilion: a pale brick storey, a long glazed hall over it that shines
## towards the park, a deep roof edge, planting, and four glass cones on a white lantern.
func _tq_pavilion(g: float) -> void:
	var r := TQ_PAVILION
	var ring := _tq_ring(r)
	var brick := Color("#d6c8b2")
	var top := g + 9.4
	_prism(ring, g, top - 1.0, brick, Color(0, 0, 0, 0), M_STONE)
	_collide(ring)
	_tq_sides(r, func(side: int, width: float) -> void:
		var lit := M_PAVILION
		if side == 2:
			# The park front: the hall's window the whole middle long, the doors under it.
			kit_curtain_grid(9.0, width - 9.0, [g + 4.5, g + 8.2], 17, Color("#ffe9c4"), TQ_BRONZE, [], lit, 0.16, 0.14, true)
			kit_curtain_grid(width * 0.5 - 12.0, width * 0.5 + 12.0, [g + 0.3, g + 3.2], 9, Color("#ffe3b4"), TQ_BRONZE, [], lit, 0.14, 0.14, true)
			kit_ledge(0.0, width, g + 3.7, 0.5, TQ_CONCRETE, 0.35)
			for u: float in [1.6, width - 7.4]:
				kit_curtain_grid(u, u + 5.8, [g + 4.6, g + 7.2], 3, Color("#ffe9c4"), TQ_BRONZE, [], lit, 0.14, 0.14, true)
		elif side == 0:
			kit_curtain_grid(4.0, width - 4.0, [g + 1.0, g + 4.4, g + 7.8], 18, Color("#ffe9c4"), TQ_BRONZE, [], lit, 0.16, 0.14, true)
		else:
			kit_curtain_grid(3.0, width - 3.0, [g + 4.5, g + 7.9], 3, Color("#ffe9c4"), TQ_BRONZE, [], lit, 0.16, 0.14, true))
	var eave := _ring_out(ring, 0.9)
	_prism(eave, top - 1.0, top, TQ_CONCRETE, TQ_GREEN, M_STONE, M_STONE)
	_soffit(eave, top - 1.0, Color("#bfb39f"))
	_tq_roof(eave, top, TQ_GREEN, 0.45, TQ_CONCRETE)
	_tq_box(86.0, 127.0, 224.6, 233.4, top, top + 1.0, TQ_WHITE.lightened(0.04), TQ_WHITE)
	for k in 4:
		_tq_axes()
		var c := _w(92.0 + 9.7 * k, 229.0)
		_mode = M_PAVILION + 0.5
		_frustum(_circle(c, 3.9, 10), top + 1.0, _circle(c, 1.0, 10), top + 3.7, Color("#d7e4ea"))
		_prism(_circle(c, 1.05, 10), top + 3.7, top + 4.1, TQ_WHITE, TQ_WHITE, M_STONE, M_STONE)
		_mode = M_STONE
		for m in 5:
			var d := Vector2.from_angle(TAU * m / 5.0)
			var foot := c + d * 3.95
			var tip := c + d * 1.0
			_beam(Vector3(foot.x, top + 1.05, foot.y), Vector3(tip.x, top + 3.8, tip.y), 0.12, TQ_WHITE)
	# Broad steps at both ends, up from the lawn.
	for s0: float in [74.5, 131.5]:
		for k in 6:
			_tq_box(s0, s0 + 7.0, 235.0, 241.0 - k * 1.0, g, g + 0.62 * (k + 1), TQ_CONCRETE)
		_collide(_tq_ring([s0, s0 + 7.0, 235.0, 241.0]))
	# The house's old name on the brick, both ends of the park front.
	kit_front_out(ring[2], ring[3], TQ_T)
	kit_face(0.02)
	kit_letters("DOM SŁOWA", 4.5, g + 7.45, 0.75, Color("#3a3631"))
	kit_letters("POLSKIEGO", _front_w - 4.5, g + 7.45, 0.75, Color("#3a3631"))
	_tq_axes()


## The park towards Miedziana: a lawn with a stone amphitheatre under the pavilion, sand paths
## that wind between dense beds, a pink and mint playground, a blue round canopy and a pond.
func _tq_park(g: float) -> void:
	_no_roof = true
	_tq_sheet(_tq_rect_points([73.0, 166.6, 236.0, 307.0]), 0.19, TQ_BED.lightened(0.06))
	# The open lawns.
	_tq_sheet(_tq_blob([Vector2(86, 243), Vector2(108, 241.5), Vector2(132, 243), Vector2(133, 258), Vector2(120, 266), Vector2(98, 265), Vector2(85, 256)]),
			0.23, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(140, 247), Vector2(157, 243), Vector2(160, 256), Vector2(148, 262), Vector2(138, 257)]), 0.23, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(112, 272), Vector2(124, 270), Vector2(126, 283), Vector2(113, 287)]), 0.23, TQ_LAWN)
	_tq_sheet(_tq_blob([Vector2(138, 270), Vector2(154, 268), Vector2(159, 279), Vector2(146, 285), Vector2(136, 280)]), 0.23, TQ_LAWN)
	# Paths, each a finger's height over the one it crosses.
	_tq_path([Vector2(74, 240), Vector2(90, 239), Vector2(110, 238.6), Vector2(130, 239), Vector2(150, 239.5), Vector2(166, 241)], 4.0, 0.285, TQ_SAND)
	_tq_path([Vector2(82, 239), Vector2(80, 252), Vector2(88, 266), Vector2(108, 270), Vector2(128, 266), Vector2(136, 254), Vector2(136, 240)], 3.6, 0.307, TQ_SAND)
	_tq_path([Vector2(108, 270), Vector2(107, 280), Vector2(118, 290), Vector2(130, 284), Vector2(131, 272), Vector2(128, 266)], 3.2, 0.329, TQ_SAND)
	_tq_path([Vector2(130, 284), Vector2(143, 290), Vector2(158, 285), Vector2(163, 272), Vector2(158, 262), Vector2(146, 265), Vector2(131, 272)], 3.2, 0.351, TQ_SAND)
	_tq_path([Vector2(88, 266), Vector2(84, 280), Vector2(90, 292), Vector2(106, 294), Vector2(118, 290)], 3.2, 0.351, TQ_SAND)
	_tq_path([Vector2(106, 294), Vector2(110, 306)], 3.0, 0.373, TQ_SAND)
	_tq_path([Vector2(143, 290), Vector2(146, 307)], 3.0, 0.373, TQ_SAND)
	# The sand circle round the blue canopy.
	_tq_sheet(_tq_circle(Vector2(134.0, 277.5), 7.0), 0.395, TQ_SAND)
	# The playground: two soft circles, pink and mint, with a hill, a slide and a swing in them.
	_tq_sheet(_tq_blob([Vector2(92, 272), Vector2(103, 272.5), Vector2(104, 283), Vector2(96, 288), Vector2(90, 281)]), 0.27, Color("#dc9a94"))
	_tq_sheet(_tq_blob([Vector2(94, 275), Vector2(100, 275), Vector2(100, 280), Vector2(94, 280)]), 0.31, Color("#9fd3bd"))
	_no_roof = false
	_tq_axes()
	var play := _w(97.0, 277.0)
	var yp: float = map.terrain_height(play.x, play.y) + 0.27
	_tq_bush(101.0, 281.5, yp, 2.4, 1.5, Color("#e8b26a"))
	# The slide's tower: four posts, a deck with rails, a ladder and a roof.
	for q: Vector2 in [Vector2(93.1, 281.1), Vector2(94.9, 281.1), Vector2(93.1, 282.9), Vector2(94.9, 282.9)]:
		_tq_box(q.x - 0.09, q.x + 0.09, q.y - 0.09, q.y + 0.09, yp - 0.3, yp + 3.5, Color("#4f7fb8"))
	_tq_box(93.0, 95.0, 281.0, 283.0, yp + 1.95, yp + 2.1, Color("#e8a23c"))
	_tq_box(93.0, 93.08, 281.1, 282.9, yp + 2.1, yp + 2.75, Color("#d75f52"))
	_tq_box(94.92, 95.0, 281.1, 282.9, yp + 2.1, yp + 2.75, Color("#d75f52"))
	_tq_box(92.8, 95.2, 280.8, 283.2, yp + 3.45, yp + 3.6, Color("#d75f52"))
	_tq_box(93.4, 94.6, 281.4, 282.6, yp + 3.6, yp + 3.9, Color("#d75f52").darkened(0.12))
	for k in 5:
		_tq_box(93.15, 94.85, 282.96, 283.04, yp + 0.3 + k * 0.36, yp + 0.38 + k * 0.36, Color("#e8c94a"))
	_collide(_circle(_w(101.0, 281.5), 2.4, 5))
	_collide(_tq_ring([93.0, 95.0, 276.6, 283.0]))
	_tq_axes()
	_tq_beam(Vector3(94.0, yp + 2.1, 281.0), Vector3(94.0, yp + 0.2, 276.6), 0.7, Color("#e8c94a"))
	for s: float in [98.0, 102.0]:
		_tq_box(s - 0.08, s + 0.08, 273.9, 274.1, yp, yp + 2.6, Color("#4f7fb8"))
	_tq_beam(Vector3(98.0, yp + 2.6, 274.0), Vector3(102.0, yp + 2.6, 274.0), 0.16, Color("#4f7fb8"))
	# The amphitheatre: three curved rows of stone seats in the lawn, open to the pavilion.
	for i in 3:
		var band: Array = []
		for k in 9:
			var ang := deg_to_rad(20.0 + 17.5 * k)
			band.append(Vector2(109.0 + cos(ang) * (9.0 + i * 2.6), 246.0 + sin(ang) * (9.0 + i * 2.6) * 0.8))
		for k in range(8, -1, -1):
			var ang := deg_to_rad(20.0 + 17.5 * k)
			band.append(Vector2(109.0 + cos(ang) * (8.1 + i * 2.6), 246.0 + sin(ang) * (8.1 + i * 2.6) * 0.8))
		var poly := PackedVector2Array()
		var low := INF
		for q: Vector2 in band:
			var w := _wl(q)
			poly.append(w)
			low = minf(low, map.terrain_height(w.x, w.y))
		_prism(poly, low, low + 0.75 + 0.28 * i, TQ_CONCRETE, TQ_CONCRETE.lightened(0.08), M_STONE, M_STONE)
		_collide(poly)
	# The blue canopy, the pond, and four blue parasols by Miedziana.
	var disc := _w(134.0, 277.5)
	var yd: float = map.terrain_height(disc.x, disc.y)
	_prism(_circle(disc, 5.0, 16), yd + 3.2, yd + 3.55, Color("#2f7fc0"), Color("#3f94d6"), M_STONE, M_STONE)
	_prism(_circle(disc, 0.22, 6), yd, yd + 3.2, TQ_WHITE, Color(0, 0, 0, 0), M_STONE)
	var pond := _w(149.0, 252.0)
	var yw: float = map.terrain_height(pond.x, pond.y)
	_prism(_circle(pond, 5.0, 16), yw, yw + 0.55, TQ_CORTEN, TQ_WATER, M_STONE, M_STONE)
	_collide(_circle(pond, 5.0, 16))
	for p: Vector2 in [Vector2(78, 298), Vector2(83, 301), Vector2(79, 304), Vector2(86, 305)]:
		var at := _wl(p)
		var y: float = map.terrain_height(at.x, at.y)
		_prism(_circle(at, 0.08, 5), y, y + 2.5, TQ_WHITE, Color(0, 0, 0, 0), M_STONE)
		_mode = M_STONE
		_frustum(_circle(at, 1.9, 8), y + 2.4, _circle(at, 0.2, 8), y + 3.0, Color("#3f94d6"), Color("#3f94d6"))
	# Big drifts of one flower each along the paths, the park's colour from above.
	for drift: Array in [[143.0, 262.0, 4.5, 2.4, 0], [121.0, 283.5, 4.0, 2.2, 1], [111.0, 299.0, 5.0, 2.4, 0], [133.0, 301.0, 5.0, 2.2, 2],
			[142.0, 294.0, 3.4, 2.6, 1], [150.0, 268.0, 3.6, 2.2, 2], [80.0, 273.0, 2.2, 5.0, 0], [79.0, 260.0, 2.2, 4.5, 1],
			[98.0, 299.5, 4.6, 2.0, 2], [156.0, 296.0, 4.0, 2.6, 0], [117.0, 266.0, 4.6, 1.8, 2]]:
		var poly := PackedVector2Array()
		var low := INF
		var high := -INF
		for k in 9:
			var a := TAU * k / 9.0
			var wave := 0.82 + 0.3 * _hash01(k * 1.9, float(drift[0]))
			var w := _wl(Vector2(float(drift[0]) + cos(a) * float(drift[2]) * wave, float(drift[1]) + sin(a) * float(drift[3]) * wave))
			poly.append(w)
			low = minf(low, map.terrain_height(w.x, w.y))
			high = maxf(high, map.terrain_height(w.x, w.y))
		var tone: Color = [Color("#8d6aa0"), Color("#d69aae"), Color("#e8e2dc")][int(drift[4])]
		_prism(poly, low, high + 0.7, TQ_BED, tone.darkened(0.12), M_STONE, M_STONE)
		_collide(poly)
		for k in 7:
			var a := TAU * k / 6.0
			var reach := 0.6 if k < 6 else 0.0
			_tq_bush(float(drift[0]) + cos(a) * float(drift[2]) * reach, float(drift[1]) + sin(a) * float(drift[3]) * reach, high + 0.7,
					1.0 + 0.3 * _hash01(k, float(drift[1])), 0.5 + 0.3 * _hash01(float(drift[0]), k), tone.lightened(0.05 * (k % 3)))
	_tq_beds([[75.0, 83.0, 243.0, 262.0], [138.0, 146.0, 243.0, 248.0], [75.0, 82.0, 266.0, 290.0], [108.0, 126.0, 294.0, 305.0],
			[128.0, 142.0, 292.0, 305.0], [148.0, 165.0, 288.0, 305.0], [88.0, 104.0, 296.0, 305.0], [160.0, 165.0, 246.0, 268.0],
			[139.0, 143.0, 266.0, 286.0], [110.0, 126.0, 262.0, 268.0]], 11)


## The joke of the future: the last tower crane of Wola, gilded, no taller than the trees, on a
## plinth by the walking lane; the plaque says OSTATNI ŻURAW WOLI ("the last crane of Wola").
func _tq_crane(g: float) -> void:
	_tq_axes()
	var at := _w(163.0, 238.6)
	var y0: float = map.terrain_height(at.x, at.y)
	_prism(_square(at, 1.5), y0, y0 + 1.1, Color("#8d8a84"), Color("#a3a09a"), M_STONE, M_STONE)
	_collide(_square(at, 1.5))
	var y := y0 + 11.0
	_prism(_square(at, 0.32), y0 + 1.1, y + 1.8, TQ_GOLD, TQ_GOLD, M_GOLD, M_GOLD)
	for bar: Array in [[at + TQ_S * 0.3, at - TQ_S * 9.0, 0.45], [at, at + TQ_S * 3.4, 0.4]]:
		var a: Vector2 = bar[0]
		var b: Vector2 = bar[1]
		var n := (b - a).normalized().orthogonal() * 0.22
		_prism(PackedVector2Array([a + n, b + n, b - n, a - n]), y, y + float(bar[2]), TQ_GOLD, TQ_GOLD, M_GOLD, M_GOLD)
	_prism(_square(at + TQ_S * 2.9, 0.5), y - 0.8, y, Color("#8d8a84"), Color("#8d8a84"), M_STONE, M_STONE)
	var hook := at - TQ_S * 6.5
	_prism(_square(hook, 0.05), y - 4.0, y, Color("#2c2f33"), Color(0, 0, 0, 0), M_STONE)
	_prism(_square(hook, 0.25), y - 4.5, y - 4.0, TQ_GOLD, TQ_GOLD, M_GOLD, M_GOLD)
	var face := at + TQ_S * 1.55
	signs.append(["OSTATNI ŻURAW WOLI", Vector3(face.x, y0 + 0.3, face.y), Vector3(TQ_S.x, 0.0, TQ_S.y),
			0.42 / (Neon.ROW_H * Neon.PIXEL), TQ_GOLD.lightened(0.3)])
