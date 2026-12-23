extends "res://scripts/landmarks/shared.gd"
## Fabryka Norblina (site `norblin`), built whole from photos (docs/areas/norblin.md): the two office
## blocks over their copper walls, the works' white lane houses, the machine hall with its raised
## lantern, the glass rolling hall, the food hall and the brick range by the west plaza.
##
## Plan coordinates (u, v) are the lane's own, the same as scripts/norblin_life.gd: u metres west
## along the lane from the gate on Żelazna, v metres south across it towards Prosta. Heights are over
## Prosta's ground. Measured by solving the camera of a daytime aerial on the streets' markings and
## correcting the orthophoto's lean by it, so a level is good to about half a metre.
##
## OpenStreetMap's outlines of "Plater" and "Galwan" come with courts carved into them that the photos
## show to be roof gardens (tools/planted_trees.py COURTS): the blocks are built closed.

const NB_ORIGIN := Vector2(-2180.0, 201.0)
const NB_EAST := Vector2(0.9371, -0.3490)
const NB_SOUTH := Vector2(0.3490, 0.9371)
## A point inside each mapped outline the model takes the place of, in (u, v).
const NB_OUTLINES := [Vector2(20.0, -40.0), Vector2(100.0, -40.0), Vector2(57.0, -14.0), Vector2(20.0, -14.0),
		Vector2(92.0, -14.0), Vector2(26.0, 12.0), Vector2(-5.0, 11.0), Vector2(77.0, 13.0), Vector2(125.0, 10.0)]

const NB_WHITE := Color("#f3f2ee")
const NB_PLINTH := Color("#c9c7c1")
const NB_ZINC := Color("#8d9397")      # the old works' light standing-seam roofs
const NB_ZINC_WARM := Color("#8f8a86")
const NB_COPPER := Color("#7f4530")
const NB_BRICK := Color("#8f5a48")
const NB_METAL := Color("#77706a")     # the offices' grey-bronze frame
const NB_METAL_DARK := Color("#4c4845")
const NB_RIB := Color("#393b3d")
## The pane material keeps a seventh of a pane's own colour under its sky, so these are far brighter
## than the sea green the glass reads as.
const NB_GLASS := Color("#7fe0c4")
const NB_GLASS_DEEP := Color("#3f9c8a")
const NB_GLASS_SMOKE := Color("#5a7470")
const NB_SHOP := Color("#4f6468")      # the halls' shop glass
const NB_IRON := Color("#2e3133")
const NB_DECK := Color("#b9b7b1")
const NB_COPING := Color("#d9dadb")
const NB_PLANT := Color("#c3cbd2")
const NB_LEAF := Color("#55703a")
const NB_SEDUM := Color("#7c8f55")

## Levels (m): the base's roof, the copper's foot and top, the four office floors, the ledge, the
## set-back floor's top (the roof garden), the roof blocks' glass and their finned crown.
const NB_BASE := 8.5
const NB_COPPER_Y0 := 9.2
const NB_FLOORS := [16.7, 20.4, 24.1, 27.8, 31.6]
const NB_LEDGE := 31.6
const NB_GARDEN := 35.4
const NB_CROWN := 38.0
const NB_TOP := 43.2


func _find_norblin() -> void:
	var zone: Array = []
	var solid: Array = []
	for at: Vector2 in NB_OUTLINES:
		var p := _nb_p(at.x, at.y)
		var best := PackedVector2Array()
		for bld in data["buildings"]:
			if float(bld["mh"]) > 0.5:
				continue
			var q := _pts(bld["p"])
			if q.size() < 3 or not Geometry2D.is_point_in_polygon(p, q):
				continue
			if best.is_empty() or absf(_area(q)) < absf(_area(best)):
				best = q
		if best.size() < 3:
			continue
		zone.append(best)
		# A block's carved court can take the outline's own centre out of it: the hull keeps it replaced.
		if absf(_area(best)) > 2000.0:
			zone.append(Geometry2D.convex_hull(best))
		else:
			solid.append(_simplify(best, 0.4))
	if zone.is_empty():
		return
	_add_site("norblin", zone)
	if sites[-1]["key"] == "norblin":
		sites[-1]["solid"] = solid


func _nb_p(u: float, v: float) -> Vector2:
	return NB_ORIGIN - NB_EAST * u + NB_SOUTH * v


## The works' own frame: local x runs east (-u), local y south (v).
func _nb_frame() -> void:
	_o = NB_ORIGIN
	_a = NB_EAST
	_b = NB_SOUTH
	_face = 0.0


func _nb_ring(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in points:
		out.append(_nb_p(p.x, p.y))
	return kit_ccw(out)


func _nb_rect(u0: float, u1: float, v0: float, v1: float) -> PackedVector2Array:
	return _nb_ring([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)])


func _nb_box(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float, wall: Color, top := Color(0, 0, 0, 0),
		mode := M_STONE) -> void:
	_prism(_nb_rect(u0, u1, v0, v1), _g + y0, _g + y1, wall, top if top.a > 0.0 else wall.lightened(0.06), mode, M_STONE)


## A front between two lane points, facing (du, dv): sets the kit's frame and returns the width.
func _nb_front(u0: float, v0: float, u1: float, v1: float, du: float, dv: float) -> float:
	return kit_front_out(_nb_p(u0, v0), _nb_p(u1, v1), _nb_p(du, dv) - _nb_p(0.0, 0.0))


func _build_norblin(site: Dictionary) -> void:
	_mode = M_STONE
	# One level for the whole works: the floors run through from Żelazna to the west plaza.
	_g = map.terrain_height(_nb_p(-8.0, 0.0).x, _nb_p(-8.0, 0.0).y)
	kit_use(Use.OFFICE)
	_nb_plater()
	_nb_galwan()
	_nb_passage()
	_nb_lane_houses()
	_nb_machine_hall()
	_nb_rolling_hall()
	_nb_food_hall()
	_nb_brick_range()
	_nb_corner_house()
	_nb_pergola(33.5, 45.6, true)
	_nb_pergola(69.4, 76.3, false)  # the way into the passage
	_nb_frame()
	# The two blocks are solid as they are drawn, the small houses as they are mapped.
	_collide(_nb_ring(NB_PLATER_BASE))
	_collide(_nb_ring(NB_GALWAN_BASE))
	for ring: PackedVector2Array in site.get("solid", []):
		_collide(ring)


# --- the office blocks ---------------------------------------------------------------------------

const NB_PLATER_BASE := [Vector2(-8.8, -19.6), Vector2(69.1, -19.6), Vector2(69.2, -91.0), Vector2(43.1, -89.2),
		Vector2(16.5, -87.3), Vector2(16.3, -74.9), Vector2(8.9, -67.7), Vector2(-8.5, -67.8)]
const NB_PLATER := [Vector2(-5.4, -23.4), Vector2(69.1, -23.4), Vector2(69.2, -91.0), Vector2(43.1, -89.2),
		Vector2(16.5, -87.3), Vector2(16.3, -74.9), Vector2(8.9, -67.7), Vector2(-5.4, -67.7)]
const NB_PLATER_SET := [Vector2(-3.4, -25.0), Vector2(67.6, -25.0), Vector2(67.7, -89.4), Vector2(43.2, -87.7),
		Vector2(18.0, -85.9), Vector2(17.8, -75.5), Vector2(9.6, -66.2), Vector2(-3.4, -66.2)]
const NB_GALWAN_BASE := [Vector2(80.5, -22.6), Vector2(150.0, -22.6), Vector2(150.2, -54.6), Vector2(140.0, -55.2),
		Vector2(140.2, -67.1), Vector2(141.9, -67.1), Vector2(143.2, -95.4), Vector2(130.8, -97.6), Vector2(81.7, -94.0)]
## Galwan steps down to Łucka at its north-east corner in three planted terraces.
const NB_GALWAN := [Vector2(80.5, -22.6), Vector2(150.0, -22.6), Vector2(150.2, -54.6), Vector2(140.0, -55.2),
		Vector2(140.2, -67.1), Vector2(141.9, -67.1), Vector2(143.2, -95.4), Vector2(130.8, -97.6), Vector2(103.5, -95.4),
		Vector2(103.5, -67.0), Vector2(80.7, -67.0)]
const NB_GALWAN_SET := [Vector2(82.4, -24.2), Vector2(148.4, -24.2), Vector2(148.6, -53.2), Vector2(138.5, -53.8),
		Vector2(138.6, -68.6), Vector2(140.4, -68.6), Vector2(141.6, -93.8), Vector2(130.9, -95.9), Vector2(105.0, -93.9),
		Vector2(105.0, -65.4), Vector2(82.5, -65.4)]
const NB_STEPS := [[-76.0, -66.7, 27.8], [-85.0, -76.0, 24.1], [-93.9, -85.0, 20.4]]


func _nb_plater() -> void:
	_nb_block_base(NB_PLATER_BASE, true)
	_nb_floors(NB_PLATER, true)
	_nb_set_back(NB_PLATER_SET)
	# The atrium's glass roof in the middle, between the roof blocks.
	_nb_box(24.0, 43.0, -65.0, -47.0, NB_GARDEN, NB_GARDEN + 0.5, NB_METAL, Color("#44535a"))
	for k in 6:
		_nb_box(25.6 + k * 3.2, 25.75 + k * 3.2, -65.0, -47.0, NB_GARDEN + 0.5, NB_GARDEN + 0.62, NB_COPING)
	_nb_crown([Vector2(-1.4, -65.0), Vector2(-1.4, -26.4), Vector2(18.3, -26.4), Vector2(18.3, -65.0)])
	_nb_crown([Vector2(42.7, -42.0), Vector2(42.7, -26.4), Vector2(66.4, -26.4), Vector2(66.4, -42.0)])
	_nb_crown([Vector2(63.9, -67.7), Vector2(56.2, -68.7), Vector2(47.2, -65.3), Vector2(46.7, -46.1),
			Vector2(61.9, -46.2), Vector2(65.6, -51.9)])
	_nb_crown([Vector2(20.0, -70.6), Vector2(66.4, -70.6), Vector2(66.4, -87.6), Vector2(44.0, -86.4), Vector2(20.0, -84.8)],
			40.6)
	# The roof garden between the roof blocks: a clipped hedge, a black pergola, small trees in white pots.
	_nb_box(24.2, 34.0, -28.6, -27.4, NB_GARDEN, NB_GARDEN + 1.3, NB_LEAF, NB_LEAF.lightened(0.1))
	_nb_box(20.0, 23.0, -45.0, -30.0, NB_GARDEN, NB_GARDEN + 0.6, NB_COPING, NB_SEDUM)
	_nb_box(24.0, 42.0, -45.6, -43.0, NB_GARDEN, NB_GARDEN + 0.6, NB_COPING, NB_SEDUM)
	_nb_roof_pergola(26.0, 32.5, -37.5, -31.0)
	for t: Array in [[21.4, -31.5, 3.6], [21.5, -35.5, 4.2], [21.3, -39.6, 3.8], [21.6, -43.4, 4.4], [26.0, -44.4, 4.0],
			[30.0, -44.2, 4.6], [34.2, -44.4, 4.1], [38.4, -44.3, 4.5], [37.0, -29.0, 2.6], [40.4, -29.2, 2.8]]:
		_nb_tree(t[0], t[1], NB_GARDEN + (0.6 if t[1] < -29.5 else 0.0), t[2])


func _nb_galwan() -> void:
	_nb_block_base(NB_GALWAN_BASE, false)
	_nb_floors(NB_GALWAN, false)
	_nb_set_back(NB_GALWAN_SET)
	for n in NB_STEPS.size():
		var s: Array = NB_STEPS[n]
		var ring := _nb_ring([Vector2(81.2 + n * 0.5, s[1]), Vector2(103.8, s[1]), Vector2(103.8, s[0]), Vector2(81.2 + n * 0.5, s[0])])
		_prism(ring, _g + NB_BASE, _g + s[2], NB_METAL_DARK, NB_DECK, M_STONE, M_STONE)
		var floors: Array = NB_FLOORS.slice(0, NB_FLOORS.find(s[2]) + 1)
		for i in ring.size():
			var out := _out(ring, ring[i], ring[(i + 1) % ring.size()])
			if out.dot(NB_EAST) > 0.9 or out.dot(NB_SOUTH) < -0.9:
				# To the north only what stands over the next terrace shows.
				var shown := floors
				if out.dot(NB_EAST) < 0.9 and n + 1 < NB_STEPS.size():
					shown = floors.slice(floors.size() - 2)
				_nb_grid(kit_front_out(ring[i], ring[(i + 1) % ring.size()], out), shown, true)
				# A hand lower than the taller block's bands, which these run into.
				_nb_floor_bands(ring, i, shown.map(func(y: float) -> float: return y - 0.08), true)
		_nb_frame()
		for k in 3:
			_nb_tree(85.6 + k * 6.6, s[0] + 2.0, s[2], 2.8 + 0.5 * (k % 2))
		var open_sides: Array = []
		var turned := kit_ccw(ring)
		for i in turned.size():
			var out := _out(turned, turned[i], turned[(i + 1) % turned.size()])
			if out.dot(NB_EAST) > 0.9 or out.dot(NB_SOUTH) < -0.9:
				open_sides.append(i)
		kit_terrace_rail(ring, _g + s[2], 1.0, NB_GLASS_SMOKE, PAL_ALUMINIUM, 0.2, open_sides)
	_nb_crown([Vector2(88.7, -64.4), Vector2(88.7, -25.6), Vector2(109.0, -25.6), Vector2(109.0, -64.4)])
	_nb_crown([Vector2(131.0, -52.4), Vector2(131.0, -25.6), Vector2(147.0, -25.6), Vector2(147.0, -52.4)])
	_nb_crown([Vector2(108.0, -92.6), Vector2(108.0, -77.6), Vector2(138.4, -77.6), Vector2(138.6, -92.6)], 41.0)
	# The birch garden between the two roof blocks on the lane's side.
	_nb_box(112.0, 128.0, -46.0, -43.0, NB_GARDEN, NB_GARDEN + 0.6, NB_COPING, NB_SEDUM)
	_nb_box(114.0, 127.0, -30.2, -28.6, NB_GARDEN, NB_GARDEN + 0.7, NB_COPING, NB_SEDUM)
	for t: Array in [[115.0, -29.4, 4.2], [118.2, -29.2, 5.0], [121.5, -29.5, 4.4], [125.2, -29.3, 5.2], [114.0, -44.4, 4.4],
			[119.0, -44.6, 4.8], [124.5, -44.4, 4.2]]:
		_nb_tree(t[0], t[1], NB_GARDEN + 0.6, t[2])


## A block's ground storeys: Plater's white wall along Żelazna with its tall dark openings, black
## ribbed walls with shop glass on the other streets, plain where the old works stand against it.
func _nb_block_base(points: Array, zelazna: bool) -> void:
	var ring := _nb_ring(points)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		var east := _b.dot(NB_EAST)
		if zelazna and east > 0.95:
			_wall(a, b, _g - 1.0, _g + NB_BASE + 0.2, _b, NB_WHITE)
			_kquad(0.1, w - 0.1, _g, _g + 0.28, 0.06, NB_PLINTH)
			# From the north corner: the openings, then blind niches down to the gate house.
			var from_north := _w(0.0, 0.0).distance_to(_nb_p(-8.5, -67.8)) < 2.0
			for k in 13:
				var at := 2.4 + k * 3.5
				var u := at if from_north else w - at
				if k in [0, 1, 2, 4, 5, 6, 8]:
					_kquad(u - 0.8, u + 0.8, _g + 0.3, _g + 6.4, 0.07, NB_WHITE.darkened(0.3))
					_kquad(u - 0.62, u + 0.8, _g + 0.3, _g + 6.2, 0.1, NB_IRON, _lit(u, _g + 1.0))
				else:
					_kquad(u - 0.8, u + 0.8, _g + 1.4, _g + 6.4, 0.04, NB_WHITE.darkened(0.07))
			continue
		_wall(a, b, _g - 1.0, _g + NB_BASE, _b, NB_RIB)
		var bays := maxi(1, roundi(w / 3.6))
		var bay := w / bays
		if w < 3.0:
			continue
		for k in bays:
			var x := bay * k
			_kquad(x + 0.35, x + bay - 0.35, _g + 0.25, _g + 4.3, 0.04, NB_SHOP,
					_nb_lit(0.75) if (k * 7 + i) % 5 < 2 else _nb_lit(-1.0))
			_nb_fin(x, 0.14, 0.2, 0.0, NB_BASE, NB_METAL_DARK)
	_nb_frame()
	_mode = M_STONE
	_cap(ring, _g + NB_BASE, NB_RIB)


## The storeys over the base: a dark ribbed recess, the copper wall on the lane's side, four office
## floors over it, the ledge with its glass rail. The faces to the lane, the passage and Łucka are a
## deep grid with big near-square panes; Żelazna gets close vertical fins with slots between them.
func _nb_floors(points: Array, zelazna: bool) -> void:
	var ring := _nb_ring(points)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		var south := out.dot(NB_SOUTH)
		var east := out.dot(NB_EAST)
		_wall(a, b, _g + NB_BASE, _g + NB_LEDGE, out, NB_METAL_DARK)
		if south > 0.95:
			_nb_copper(w)
			_nb_grid(w, NB_FLOORS, false)
			_nb_floor_bands(ring, i, NB_FLOORS, false)
		elif zelazna and east > 0.95:
			_nb_slots(w)
			_nb_ring_band(ring, i, 0.47, NB_LEDGE - 0.5, NB_LEDGE, NB_METAL)
		else:
			# Over Galwan's terraces only the upper floors show.
			var mid := (a + b) * 0.5
			var floors: Array = NB_FLOORS
			if not zelazna and mid.distance_to(_nb_p(92.1, -67.0)) < 2.0:
				floors = NB_FLOORS.slice(3)
			elif not zelazna and mid.distance_to(_nb_p(103.5, -81.2)) < 2.0:
				floors = NB_FLOORS.slice(2)
			_nb_grid(w, floors, true)
			_nb_floor_bands(ring, i, floors, true)
			if floors.size() < NB_FLOORS.size():
				continue
			for k in roundi(w / 1.8):
				_nb_fin((k + 0.5) * w / roundi(w / 1.8), 0.1, 0.2, NB_BASE, NB_FLOORS[0] - 0.3, NB_METAL)
	_nb_frame()
	_mode = M_STONE
	_cap(ring, _g + NB_LEDGE, NB_DECK)
	kit_terrace_rail(ring, _g + NB_LEDGE, 0.95, NB_GLASS_SMOKE, NB_COPING, 0.2)


## The halls' and bars' glass at night: lit in `tone` (0.6 amber, 0.75 warm white) while they are open,
## or dark for a negative one.
func _nb_lit(tone: float) -> float:
	return pack_pane(PANE_OFFICE, 0.99, 0.5) if tone < 0.0 else pack_pane(PANE_LOBBY, 0.1, tone)


## A vertical fin at u on the current front: its face and two cheeks. Heights over the works' ground.
func _nb_fin(u: float, hw: float, depth: float, y0: float, y1: float, col: Color) -> void:
	_kquad(u - hw, u + hw, _g + y0, _g + y1, _face + depth, col)
	var keep := _mode
	_mode = M_STONE
	for s: float in [-1.0, 1.0]:
		var p := _w(u + s * hw, _face)
		var q := _w(u + s * hw, _face + depth)
		_quad(Vector3(p.x, _g + y0, p.y), Vector3(q.x, _g + y0, q.y), Vector3(q.x, _g + y1, q.y), Vector3(p.x, _g + y1, p.y),
				Vector3(_a.x, 0.0, _a.y) * s, col.darkened(0.12))
	_mode = keep


## A fin folded to an edge, two faces that catch the light apart: what the roof blocks and the set-back
## floor carry by the hundred, for two thirds of a square fin's triangles.
func _nb_fold(u: float, hw: float, depth: float, y0: float, y1: float, col: Color) -> void:
	var keep := _mode
	_mode = M_STONE
	var tip := _w(u, _face + depth)
	for s: float in [-1.0, 1.0]:
		var foot := _w(u + s * hw, _face)
		var n := (_b * hw + _a * s * depth).normalized()
		_quad(Vector3(foot.x, _g + y0, foot.y), Vector3(tip.x, _g + y0, tip.y), Vector3(tip.x, _g + y1, tip.y),
				Vector3(foot.x, _g + y1, foot.y), Vector3(n.x, 0.0, n.y), col)
	_mode = keep


## A horizontal band on the current front: its face and its top.
func _nb_band(u0: float, u1: float, depth: float, y0: float, y1: float, col: Color) -> void:
	_kquad(u0, u1, _g + y0, _g + y1, _face + depth, col)
	var keep := _mode
	_mode = M_STONE
	var p0 := _w(u0, _face)
	var p1 := _w(u1, _face)
	var q0 := _w(u0, _face + depth)
	var q1 := _w(u1, _face + depth)
	_quad(Vector3(p0.x, _g + y1, p0.y), Vector3(p1.x, _g + y1, p1.y), Vector3(q1.x, _g + y1, q1.y), Vector3(q0.x, _g + y1, q0.y),
			Vector3.UP, col.lightened(0.08))
	_mode = keep


## A band along edge `i` of `ring`, mitred into its neighbours at the corners: its face and its top.
func _nb_ring_band(ring: PackedVector2Array, i: int, depth: float, y0: float, y1: float, col: Color) -> void:
	var outer := _ring_out(ring, depth)
	var j := (i + 1) % ring.size()
	var out := _out(ring, ring[i], ring[j])
	var keep := _mode
	_mode = M_STONE
	_quad(Vector3(outer[i].x, _g + y0, outer[i].y), Vector3(outer[j].x, _g + y0, outer[j].y), Vector3(outer[j].x, _g + y1, outer[j].y),
			Vector3(outer[i].x, _g + y1, outer[i].y), Vector3(out.x, 0.0, out.y), col)
	_quad(Vector3(ring[i].x, _g + y1, ring[i].y), Vector3(ring[j].x, _g + y1, ring[j].y), Vector3(outer[j].x, _g + y1, outer[j].y),
			Vector3(outer[i].x, _g + y1, outer[i].y), Vector3.UP, col.lightened(0.08))
	_mode = keep


## The office grid: in every bay a big pane and a narrow opening one, and deep posts; the floors' bands
## are `_nb_floor_bands`. `far` faces (away from the lane) have no narrow pane.
func _nb_grid(w: float, floors: Array, far: bool) -> void:
	var bays := maxi(1, roundi(w / 3.6))
	var bay := w / bays
	for r in floors.size() - 1:
		var y0: float = floors[r]
		var y1: float = floors[r + 1]
		for k in bays:
			var x := bay * k
			var h := _hash01(k * 1.7 + 0.3, r * 2.9)
			var glass := NB_GLASS if h < 0.45 else (NB_GLASS_DEEP if h < 0.8 else NB_GLASS_SMOKE)
			var pane := _lit(x + 0.1, _g + y0, bay, 3.7)
			var split := x + bay - 0.25 if far else x + bay * 0.7
			_kquad(x + 0.22, split, _g + y0 + 0.42, _g + y1 - 0.3, _face + 0.05, glass, pane)
			if not far:
				_kquad(split + 0.16, x + bay - 0.22, _g + y0 + 0.42, _g + y1 - 0.3, _face + 0.05, glass.darkened(0.2), pane)
	for k in bays + 1:
		_nb_fin(clampf(bay * k, 0.12, w - 0.12), 0.12, 0.26, floors[0], floors[-1], NB_METAL)


## The band at every floor along edge `i` of `ring`, double on the lane's side.
func _nb_floor_bands(ring: PackedVector2Array, i: int, floors: Array, far: bool) -> void:
	for r in floors.size():
		var y: float = floors[r]
		var top := r == floors.size() - 1
		_nb_ring_band(ring, i, 0.42, y - 0.12, y + (0.0 if top else 0.18), NB_METAL)
		if not far or top:
			_nb_ring_band(ring, i, 0.32, y - (0.62 if top else 0.36), y - (0.3 if top else 0.2), NB_METAL.darkened(0.12))


## Żelazna's face: dark fins from the white wall to the ledge, slots of glass between them on the
## office floors, two in three, so the wall reads closed from down the street.
func _nb_slots(w: float) -> void:
	var n := roundi(w / 1.55)
	var step := w / n
	for k in n:
		_nb_fin((k + 0.5) * step, 0.3, 0.42, NB_BASE, NB_LEDGE - 0.5, NB_METAL.darkened(0.12))
		for r in NB_FLOORS.size() - 1:
			if (k + r * 2) % 7 == 3:
				continue
			_kquad((k + 0.5) * step + 0.36, (k + 1.5) * step - 0.36, _g + NB_FLOORS[r] + 0.5, _g + NB_FLOORS[r + 1] - 0.5,
					_face + 0.05, NB_GLASS_SMOKE, _lit(k * step, _g + NB_FLOORS[r], 3.1, 3.7))


## The copper wall over the lane: big rusted sheets, each its own tone, a smooth strip here and there.
## At night uplights on the old roofs wash it in pools: a sheet's height in the shader is its distance
## from the nearest lamp, so the light fades between them and up the wall.
func _nb_copper(w: float) -> void:
	var cols := roundi(w / 2.5)
	var step := w / cols
	var rise := (NB_FLOORS[0] - 0.5 - NB_COPPER_Y0) / 3.0
	var keep := _mode
	var n := Vector3(_b.x, 0.0, _b.y)
	for c in cols:
		var smooth := c % 9 == 4
		# A lamp stands under every sixth joint: two sheets each side of it take the full wash, which
		# fades to where the soft wash of the sheets between the lamps begins.
		var near := (c + 2) % 6 < 4
		_mode = M_STONE + (FLOOD_WARM if near else FLOOD_SOFT)
		for r in 3:
			var h := _hash01(c * 2.3 + 0.7, r * 1.9 + 4.0) - 0.5
			var col := NB_COPPER.lightened(0.09) if smooth else (NB_COPPER.lightened(h * 0.16) if h > 0.0 else NB_COPPER.darkened(-h * 0.3))
			var x0 := c * step
			var x1 := (c + 1) * step
			var y0 := NB_COPPER_Y0 + r * rise
			var y1 := NB_COPPER_Y0 + (r + 1) * rise
			var pts: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for q: Vector2 in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]:
				var p := _w(q.x, _face + 0.24)
				pts.append(Vector3(p.x, _g + q.y, p.y))
				var lamp := absf(fposmod(q.x + 3.0 * step, 6.0 * step) - 3.0 * step)
				uvs.append(Vector2(q.x, Vector2(lamp, (q.y - NB_COPPER_Y0) * 0.6).length() * 3.4 if near else (lamp - 2.0 * step) * 2.0))
			_quad(pts[0], pts[1], pts[2], pts[3], n, col, uvs[0], uvs[1], uvs[2], uvs[3], 99.0)
	_mode = keep


## The set-back floor over the ledge, thick fins with a pane between each two, and the roof deck.
func _nb_set_back(points: Array) -> void:
	var ring := _nb_ring(points)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		_wall(a, b, _g + NB_LEDGE, _g + NB_GARDEN, out, NB_METAL_DARK)
		var far := out.dot(NB_SOUTH) < 0.9 and out.dot(NB_EAST) < 0.9
		var n := maxi(1, roundi(w / (3.0 if far else 1.55)))
		var step := w / n
		for k in n:
			_nb_fold((k + 0.5) * step, 0.36, 0.36, NB_LEDGE, NB_GARDEN - 0.35, NB_METAL)
			if k < n - 1:
				_kquad((k + 0.5) * step + 0.3, (k + 1.5) * step - 0.3, _g + NB_LEDGE + 0.3, _g + NB_GARDEN - 0.5, _face + 0.05,
						NB_GLASS_SMOKE, _lit(k * step, _g + NB_LEDGE + 0.5, 3.1, 3.7))
		_nb_ring_band(ring, i, 0.4, NB_GARDEN - 0.35, NB_GARDEN + 0.1, NB_METAL)
	_nb_frame()
	_mode = M_STONE
	_cap(ring, _g + NB_GARDEN, NB_DECK)
	kit_terrace_rail(ring, _g + NB_GARDEN, 1.0, NB_GLASS_SMOKE, NB_COPING, 0.1)


## A block on the roof: a recessed glass storey under a tall blind crown of close fins, open on top
## behind a pale coping, with the plant's silver ducts on its floor.
func _nb_crown(points: Array, top := NB_TOP) -> void:
	var ring := _nb_ring(points)
	var glass := _grown(ring, -0.9)
	for i in glass.size():
		var a := glass[i]
		var b := glass[(i + 1) % glass.size()]
		var w := kit_front_out(a, b, _out(glass, a, b))
		_wall(a, b, _g + NB_GARDEN, _g + NB_CROWN, _b, NB_METAL_DARK)
		var n := maxi(1, roundi(w / 2.4))
		for k in n:
			_kquad(k * w / n + 0.06, (k + 1) * w / n - 0.06, _g + NB_GARDEN + 0.15, _g + NB_CROWN - 0.1, _face + 0.04,
					NB_GLASS_DEEP, _lit(k * w / n, _g + NB_GARDEN + 0.5, 4.8, 3.7))
	_soffit(ring, _g + NB_CROWN, NB_METAL_DARK)
	var inner := _ring_out(ring, -0.4)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		var w := kit_front_out(a, b, out)
		_wall(a, b, _g + NB_CROWN, _g + top, out, NB_METAL.darkened(0.3))
		var far := out.dot(NB_SOUTH) < 0.7 and out.dot(NB_EAST) < 0.7
		var n := maxi(2, roundi(w / (2.1 if far else 1.2)))
		for k in n:
			var jog := (_hash01(k * 1.3 + 2.0, w) - 0.5) * 0.3
			_nb_fold((k + 0.5) * w / n + jog, 0.4 if not far else 0.62, 0.34, NB_CROWN, top - 0.02, NB_METAL.lightened(0.04))
		var p := inner[i]
		var q := inner[(i + 1) % ring.size()]
		_quad(Vector3(p.x, _g + top - 1.2, p.y), Vector3(q.x, _g + top - 1.2, q.y), Vector3(q.x, _g + top, q.y),
				Vector3(p.x, _g + top, p.y), Vector3(-out.x, 0.0, -out.y), NB_PLANT)
	_strip(inner, _ring_out(ring, 0.3), _g + top, NB_COPING)
	_cap(inner, _g + top - 1.2, NB_DECK.lightened(0.12))
	# The plant: long ducts and units along the block's longer axis.
	var ax := _long_side(ring)
	var c := _centre(ring)
	var along: Vector2 = ax[0]
	var across := Vector2(-along.y, along.x)
	var half: float = ax[1] * 0.5 - 2.6
	for d: Array in [[-3.4, 0.55, 0.9], [-0.6, 0.8, 1.3], [2.6, 0.5, 0.8]]:
		var mid := c + across * float(d[0])
		var y := _g + top - 1.2 + float(d[1])
		if Geometry2D.is_point_in_polygon(mid + along * half, inner) and Geometry2D.is_point_in_polygon(mid - along * half, inner):
			_beam(Vector3(mid.x - along.x * half, y, mid.y - along.y * half), Vector3(mid.x + along.x * half, y, mid.y + along.y * half),
					d[2], NB_PLANT)
	for f: float in [-0.7, 0.1, 0.75]:
		var at := c + along * half * f + across * 5.2 * (1.0 if f > 0.0 else -1.0)
		if Geometry2D.is_point_in_polygon(at, _ring_out(ring, -2.0)):
			_prism(PackedVector2Array([at - along * 1.6 - across * 1.1, at + along * 1.6 - across * 1.1, at + along * 1.6 + across * 1.1,
					at - along * 1.6 + across * 1.1]), _g + top - 1.2, _g + top + 0.5, NB_PLANT, NB_COPING, M_STONE, M_STONE)
	_nb_frame()


## A ring's longest edge: [its direction, its length].
func _long_side(ring: PackedVector2Array) -> Array:
	var best := [Vector2.RIGHT, 0.0]
	for i in ring.size():
		var d := ring[(i + 1) % ring.size()] - ring[i]
		if d.length() > float(best[1]):
			best = [d.normalized(), d.length()]
	return best


func _nb_tree(u: float, v: float, y: float, h: float) -> void:
	_varso_tree(_nb_p(u, v), _g + y, h, h * 0.3)


func _nb_roof_pergola(u0: float, u1: float, v0: float, v1: float) -> void:
	var y := NB_GARDEN + 2.7
	for u: float in [u0, u1]:
		for v: float in [v0, v1]:
			_nb_box(u - 0.08, u + 0.08, v - 0.08, v + 0.08, NB_GARDEN, y, NB_IRON)
	for k in 9:
		var v := lerpf(v0, v1, k / 8.0)
		_nb_box(u0 - 0.3, u1 + 0.3, v - 0.12, v + 0.12, y, y + 0.16, NB_IRON)


## The covered passage between the blocks: a glass roof on steel ribs, and over its mouth on the lane
## a screen of white louvres beside a dark glazed strip.
func _nb_passage() -> void:
	var roof := _nb_rect(69.4, 80.4, -90.0, -23.4)
	_mode = M_GLASS_ROOF
	_cap(roof, _g + 16.0, Color("#9db4be"))
	_mode = M_STONE
	_soffit(roof, _g + 15.9, NB_METAL_DARK)
	for k in 16:
		_nb_box(69.2, 80.6, -88.6 + k * 4.3, -88.4 + k * 4.3, 16.0, 16.25, NB_METAL)
	var w := _nb_front(69.2, -23.2, 80.5, -23.2, 0.0, 1.0)
	_kquad(0.0, w, _g + 5.0, _g + 16.3, 0.0, NB_METAL_DARK)
	# The lane's frame runs west: the glazed strip is on the Galwan side.
	var east_first := _w(0.0, 0.0).distance_to(_nb_p(69.2, -23.2)) < 1.0
	var s0 := 0.3 if east_first else 3.4
	var s1 := s0 + w - 3.7
	for k in 20:
		_kquad(s0, s1, _g + 5.3 + k * 0.53, _g + 5.68 + k * 0.53, 0.06, NB_COPING)
	var g0 := w - 3.2 if east_first else 0.3
	for r in 4:
		_kquad(g0, g0 + 2.9, _g + 5.3 + r * 2.7, _g + 7.8 + r * 2.7, 0.06, NB_SHOP, _nb_lit(0.75))
	_nb_frame()


# --- the old works -------------------------------------------------------------------------------

## A long house under a gable roof. `along_u`: the ridge runs with the lane, else across it. The plan is
## u0..u1, v0..v1; `e0` and `e1` are the eaves at the low and the high end of the axis across the ridge,
## `rc` where the ridge stands on that axis, `rh` its height. `hip0`, `hip1`: how far the ridge stops
## short of the low and the high end of its own axis (0 leaves a gable there).
func _nb_gable(u0: float, u1: float, v0: float, v1: float, along_u: bool, e0: float, e1: float, rc: float, rh: float,
		wall: Color, roof: Color, hip0 := 0.0, hip1 := 0.0, over := 0.4, seam := 1.5) -> void:
	_nb_frame()
	_mode = M_STONE
	var s0 := u0 if along_u else v0
	var s1 := u1 if along_u else v1
	var c0 := v0 if along_u else u0
	var c1 := v1 if along_u else u1
	var plan := func(s: float, c: float) -> Vector2: return Vector2(s, c) if along_u else Vector2(c, s)
	var at := func(s: float, c: float, y: float) -> Vector3:
		var q: Vector2 = plan.call(s, c)
		var p := _nb_p(q.x, q.y)
		return Vector3(p.x, _g + y, p.y)
	var loc := func(s: float, c: float, y: float) -> Vector3:
		var q: Vector2 = plan.call(s, c)
		return Vector3(-q.x, _g + y, q.y)
	# The long walls and the ends (each a wall and, without a hip, its gable).
	for side: Array in [[c0, e0, -1.0], [c1, e1, 1.0]]:
		var p: Vector2 = plan.call(s0, side[0])
		var q: Vector2 = plan.call(s1, side[0])
		var out: Vector2 = plan.call(0.0, side[2])
		_wall(_nb_p(p.x, p.y), _nb_p(q.x, q.y), _g - 1.0, _g + side[1], _nb_p(out.x, out.y) - NB_ORIGIN, wall)
	for end: Array in [[s0, hip0, -1.0], [s1, hip1, 1.0]]:
		var p: Vector2 = plan.call(end[0], c0)
		var q: Vector2 = plan.call(end[0], c1)
		var out2: Vector2 = plan.call(end[2], 0.0)
		var out := _nb_p(out2.x, out2.y) - NB_ORIGIN
		var low := minf(e0, e1)
		_wall(_nb_p(p.x, p.y), _nb_p(q.x, q.y), _g - 1.0, _g + low, out, wall)
		if end[1] > 0.0:
			continue
		var n := Vector3(out.x, 0.0, out.y)
		var a: Vector3 = at.call(end[0], c0, low)
		var b: Vector3 = at.call(end[0], c1, low)
		var top0: Vector3 = at.call(end[0], c0, e0)
		var top1: Vector3 = at.call(end[0], c1, e1)
		var apex: Vector3 = at.call(end[0], rc, rh)
		var width := c1 - c0
		for t: Array in [[a, b, apex, 0.0, width, rc - c0], [a, apex, top0, 0.0, rc - c0, 0.0], [b, top1, apex, width, width, rc - c0]]:
			if (t[1] as Vector3 - t[0]).cross(t[2] - t[0]).length() > 0.05:
				_tri(t[0], t[1], t[2], n, wall, Vector2(t[3], t[0].y - _g), Vector2(t[4], t[1].y - _g), Vector2(t[5], t[2].y - _g), rh)
	# The pitches, carried over the walls by `over`, 0.12 m above their tops.
	var g0 := (rh - e0) / (rc - c0)
	var g1 := (rh - e1) / (c1 - rc)
	var o0 := over if hip0 == 0.0 else over * 1.0
	var a0 := s0 - o0
	var a1 := s1 + over
	var lift := 0.12
	var y0 := e0 - over * g0 + lift
	var y1 := e1 - over * g1 + lift
	var r0 := s0 + hip0 if hip0 > 0.0 else a0
	var r1 := s1 - hip1 if hip1 > 0.0 else a1
	kit_seamed_pitch(loc.call(a0, c0 - over, y0), loc.call(a1, c0 - over, y0), loc.call(r0, rc, rh + lift), loc.call(r1, rc, rh + lift), roof, seam)
	kit_seamed_pitch(loc.call(a0, c1 + over, y1), loc.call(a1, c1 + over, y1), loc.call(r0, rc, rh + lift), loc.call(r1, rc, rh + lift), roof, seam)
	if hip0 > 0.0:
		kit_seamed_pitch(loc.call(a0, c0 - over, y0), loc.call(a0, c1 + over, y1), loc.call(r0, rc, rh + lift), loc.call(r0, rc, rh + lift), roof.darkened(0.04), seam)
	if hip1 > 0.0:
		kit_seamed_pitch(loc.call(a1, c0 - over, y0), loc.call(a1, c1 + over, y1), loc.call(r1, rc, rh + lift), loc.call(r1, rc, rh + lift), roof.darkened(0.04), seam)
	# The roof's edge: a gutter board along the eaves, a flashing up each gable, a ridge cap.
	var edge := roof.darkened(0.38)
	for side: Array in [[c0 - over, y0, -1.0], [c1 + over, y1, 1.0]]:
		var o2: Vector2 = plan.call(0.0, side[2])
		var on := _nb_p(o2.x, o2.y) - NB_ORIGIN
		_quad(at.call(a0, side[0], side[1] - 0.24), at.call(a1, side[0], side[1] - 0.24), at.call(a1, side[0], side[1] + 0.02),
				at.call(a0, side[0], side[1] + 0.02), Vector3(on.x, 0.0, on.y), edge)
		# The eave's underside, from the gutter back to the wall.
		var wall_c: float = side[0] - side[2] * over
		_quad(at.call(a0, side[0], side[1] - 0.24), at.call(a1, side[0], side[1] - 0.24), at.call(a1, wall_c, side[1] - 0.24),
				at.call(a0, wall_c, side[1] - 0.24), Vector3.DOWN, edge)
	for end: Array in [[a0, hip0, -1.0], [a1, hip1, 1.0]]:
		var o2: Vector2 = plan.call(end[2], 0.0)
		var on := _nb_p(o2.x, o2.y) - NB_ORIGIN
		var n := Vector3(on.x, 0.0, on.y)
		if end[1] > 0.0:
			_quad(at.call(end[0], c0 - over, y0 - 0.24), at.call(end[0], c1 + over, y1 - 0.24), at.call(end[0], c1 + over, y1 + 0.02),
					at.call(end[0], c0 - over, y0 + 0.02), n, edge)
			continue
		for half: Array in [[c0 - over, y0], [c1 + over, y1]]:
			_quad(at.call(end[0], half[0], half[1] - 0.26), at.call(end[0], rc, rh + lift - 0.26), at.call(end[0], rc, rh + lift + 0.03),
					at.call(end[0], half[0], half[1] + 0.03), n, edge)


## A row of iron-framed windows on the current front.
func _nb_windows(at: Array, y: float, h: float, hw: float, frame: Color, bars := Bars.GRID, sill := false) -> void:
	for u: float in at:
		kit_casement(u, _g + y, h, hw, frame, NB_GLASS_SMOKE, bars, sill)


## A door or shop window of the lane: dark steel, its glass lit warm in the evening.
func _nb_door(u: float, hw: float, h: float, bars := 1) -> void:
	_kquad(u - hw - 0.09, u + hw + 0.09, _g, _g + h + 0.09, _face + 0.07, NB_IRON)
	var n := bars + 1
	for k in n:
		var x0 := u - hw + 2.0 * hw * k / n + 0.03
		var x1 := u - hw + 2.0 * hw * (k + 1) / n - 0.03
		_kquad(x0, x1, _g + 0.25, _g + h * 0.7, _face + 0.1, NB_SHOP, _nb_lit(0.6))
		_kquad(x0, x1, _g + h * 0.7 + 0.07, _g + h, _face + 0.1, NB_SHOP, _nb_lit(0.6))


func _nb_lane_houses() -> void:
	# The gate house on Żelazna, its gable to the lane, and the long house behind it in two lengths
	# with a white fire wall between them.
	_nb_gable(-0.6, 19.6, -19.6, -8.0, true, 7.7, 7.7, -15.2, 11.1, NB_WHITE, NB_ZINC)
	_nb_gable(19.6, 33.2, -19.6, -8.2, true, 7.4, 7.4, -15.2, 10.5, NB_WHITE, NB_ZINC.lightened(0.03))
	_nb_gable(-9.1, -0.6, -19.55, -2.2, false, 7.8, 7.8, -4.8, 11.3, NB_WHITE, NB_ZINC.darkened(0.05))
	_nb_gable(45.8, 69.2, -19.5, -7.8, true, 7.5, 7.5, -14.8, 10.7, NB_WHITE, NB_ZINC)
	_nb_gable(76.5, 107.7, -19.4, -7.65, true, 7.5, 7.5, -14.8, 10.7, NB_WHITE, NB_ZINC.lightened(0.02))
	# Lane fronts: [u0, u1, v, the bays' u offsets from u0, the doors among them].
	for f: Array in [[-0.5, 19.5, -8.0, 5, [1, 3], true], [19.7, 33.1, -8.2, 5, [1, 3], false],
			[45.9, 69.1, -7.8, 7, [0, 3, 5], false], [76.6, 107.6, -7.65, 9, [1, 4, 7], false]]:
		var w := _nb_front(f[0], f[2], f[1], f[2], 0.0, 1.0)
		var ups: Array = []
		for k: int in f[3]:
			var u := w * (k + 0.5) / float(f[3])
			ups.append(u)
			if k in f[4]:
				_nb_door(u, 0.75, 2.9)
			else:
				_nb_door(u, 0.95, 2.6, 2) if not f[5] else kit_casement(u, _g + 1.0, 1.7, 0.55, NB_COPING, NB_GLASS_SMOKE, Bars.CROSS, true)
		_nb_windows(ups, 5.35, 1.45, 0.56, NB_COPING if f[5] else NB_IRON, Bars.CROSS if f[5] else Bars.GRID, f[5])
		_nb_band(0.0, w, 0.06, 4.42, 4.6, NB_WHITE.darkened(0.12))
		_kquad(0.0, w, _g, _g + 0.35, 0.03, NB_PLINTH)
		for u: float in [0.3, w - 0.3]:
			_nb_fin(u, 0.06, 0.12, 0.0, 7.2, NB_IRON)
	# The gate house: five windows on two floors to Żelazna, two over each other to the lane.
	var gw := _nb_front(-9.1, -19.6, -9.1, -2.2, -1.0, 0.0)
	var five: Array = []
	for k in 5:
		five.append(gw * (k + 0.5) / 5.0)
	_nb_windows(five, 1.1, 1.8, 0.5, NB_COPING, Bars.CROSS, true)
	_nb_windows(five, 5.0, 1.8, 0.5, NB_COPING, Bars.CROSS, true)
	_nb_band(0.0, gw, 0.08, 3.9, 4.1, NB_WHITE.darkened(0.14))
	_kquad(0.0, gw, _g, _g + 0.45, 0.03, NB_PLINTH)
	for u in five:
		_nb_band(u - 0.75, u + 0.75, 0.2, 4.78, 4.9, NB_IRON)
		_nb_band(u - 0.75, u + 0.75, 0.2, 0.88, 1.0, NB_IRON)
	gw = _nb_front(-9.1, -2.2, -0.6, -2.2, 0.0, 1.0)
	_nb_windows([gw * 0.32, gw * 0.7], 1.1, 1.7, 0.5, NB_COPING, Bars.CROSS, true)
	_nb_windows([gw * 0.32, gw * 0.7], 5.0, 1.7, 0.5, NB_COPING, Bars.CROSS, true)
	_nb_windows([gw * 0.5], 7.9, 1.5, 0.45, NB_COPING, Bars.CROSS, true)
	_nb_frame()
	# Chimneys, roof hatches and vents, where the aerial shows them.
	for c: Array in [[3.4, -15.2, 12.3], [-3.6, -12.6, 12.4], [-5.8, -10.4, 12.2], [21.0, -15.6, 12.0]]:
		_nb_box(c[0] - 0.5, c[0] + 0.5, c[1] - 0.45, c[1] + 0.45, 9.4, c[2], NB_WHITE, NB_WHITE.darkened(0.12))
		_nb_box(c[0] - 0.6, c[0] + 0.6, c[1] - 0.55, c[1] + 0.55, c[2] - 0.35, c[2] - 0.15, NB_WHITE.darkened(0.1))
	_nb_box(19.45, 19.8, -19.7, -7.9, 7.0, 7.9, NB_WHITE, NB_COPING)
	for r: Array in [[6.2, -12.4, 7.7, 11.1, -8.0], [10.6, -11.4, 7.7, 11.1, -8.0], [22.6, -11.9, 7.4, 10.5, -8.2], [54.0, -11.5, 7.5, 10.7, -7.8],
			[60.2, -12.2, 7.5, 10.7, -7.8], [86.0, -11.8, 7.5, 10.7, -7.65], [98.5, -12.4, 7.5, 10.7, -7.65]]:
		_nb_rooflight(r[0], r[1], 1.6, 1.9, r[2], r[3], r[4], -15.0)
	for q: Array in [[49.5, -12.0, 9.4], [64.4, -10.4, 9.0], [80.6, -11.0, 9.1], [92.0, -12.8, 9.9], [104.2, -10.8, 9.0], [28.4, -10.8, 8.9]]:
		_nb_box(q[0] - 0.16, q[0] + 0.16, q[1] - 0.16, q[1] + 0.16, 7.6, q[2] + 0.4, NB_ZINC.darkened(0.25))


## A framed skylight on a south pitch that falls from the ridge (at `rv`, height `rh`) to the eave (at
## `ev`, height `eh`), centred at (u, v).
func _nb_rooflight(u: float, v: float, du: float, dv: float, eh: float, rh: float, ev: float, rv: float) -> void:
	var fall := (rh - eh) / (ev - rv)
	kit_pitch_rooflight(Vector3(-u, _g + eh + (ev - v) * fall + 0.14, v), Vector2(du, dv), Vector2(0.0, -fall), NB_IRON, Color("#46555c"))


## The machine hall: white walls, a long pitch down to Prosta and a short one to the lane, and on the
## ridge a glazed lantern under a roof of its own.
func _nb_machine_hall() -> void:
	_nb_gable(11.0, 42.3, 3.4, 22.0, true, 8.6, 7.1, 9.7, 11.0, NB_WHITE, NB_ZINC)
	# Prosta: eight tall gridded windows, a narrow strip over each.
	var w := _nb_front(11.0, 22.0, 42.3, 22.0, 0.0, 1.0)
	for k in 8:
		var u := w * (k + 0.5) / 8.0
		_kquad(u - 1.2, u + 1.2, _g + 1.7, _g + 4.6, 0.05, NB_IRON)
		for c in 3:
			for r in 2:
				_kquad(u - 1.12 + c * 0.76, u - 0.44 + c * 0.76, _g + 1.78 + r * 1.41, _g + 3.09 + r * 1.41, 0.08, NB_SHOP,
						_nb_lit(0.6) if (k + r) % 3 != 0 else _nb_lit(-1.0))
		_kquad(u - 1.2, u + 1.2, _g + 5.4, _g + 6.1, 0.05, NB_IRON)
		for c in 3:
			_kquad(u - 1.12 + c * 0.76, u - 0.44 + c * 0.76, _g + 5.47, _g + 6.03, 0.08, NB_SHOP, _nb_lit(0.6))
	_kquad(0.0, w, _g, _g + 0.5, 0.03, NB_PLINTH)
	# The gable to the gate: a round window, three tall ones and a door under it.
	w = _nb_front(11.0, 3.4, 11.0, 22.0, -1.0, 0.0)
	var flip := _w(0.0, 0.0).distance_to(_nb_p(11.0, 3.4)) > 1.0
	var at := func(v: float) -> float: return w - (v - 3.4) if flip else v - 3.4
	_nb_windows([at.call(6.4), at.call(11.6), at.call(14.4), at.call(19.4)], 1.3, 2.5, 0.75, NB_IRON)
	var eye := _w(at.call(12.4), 0.07)
	_mode = M_STONE
	_disc(Vector3(eye.x, _g + 8.4, eye.y), Vector3(_b.x, 0.0, _b.y), 0.85, 14, NB_IRON)
	w = _nb_front(42.3, 3.4, 42.3, 22.0, 1.0, 0.0)
	_nb_windows([w * 0.2, w * 0.5, w * 0.8], 1.3, 2.7, 0.9, NB_IRON)
	w = _nb_front(11.0, 3.4, 42.3, 3.4, 0.0, -1.0)
	for k in 6:
		_nb_door(w * (k + 0.5) / 6.0, 1.1, 3.4, 2)
	# The lantern: grey seamed walls with a long dark ribbon of glass, its own small gable.
	_nb_gable(19.6, 40.0, 7.6, 12.2, true, 12.5, 12.5, 9.9, 13.6, NB_ZINC.darkened(0.3), NB_ZINC, 0.0, 0.0, 0.35)
	for side: Array in [[12.2, 1.0], [7.6, -1.0]]:
		w = _nb_front(19.6, side[0], 40.0, side[0], 0.0, side[1])
		_kquad(0.5, w - 0.5, _g + 10.7, _g + 12.2, 0.05, NB_IRON)
		for k in 14:
			var x := 0.6 + (w - 1.2) * k / 14.0
			_kquad(x + 0.05, x + (w - 1.2) / 14.0 - 0.05, _g + 10.8, _g + 12.1, 0.08, NB_SHOP, _nb_lit(0.6))
	_nb_frame()
	for q: Array in [[14.0, 14.4], [15.2, 14.7], [16.4, 14.2], [13.6, 7.0], [15.4, 6.6]]:
		_nb_box(q[0] - 0.28, q[0] + 0.28, q[1] - 0.28, q[1] + 0.28, 8.6, 11.2, NB_PLANT, NB_COPING)
	# The white plant box on the lane's edge of the roof.
	_nb_box(11.8, 14.6, 3.6, 5.2, 8.5, 11.0, NB_COPING, NB_PLANT)
	for r: Array in [[24.0, 17.4], [33.0, 17.4]]:
		_nb_rooflight(r[0], r[1], 2.0, 1.4, 7.1, 11.0, 22.0, 9.7)


## The rolling hall on Prosta ("Verit"): a wall of glass two storeys high to the street, rusted sheets
## on its ends and to the lane, one wide grey roof with a copper edge.
func _nb_rolling_hall() -> void:
	_nb_gable(50.6, 103.4, 6.2, 20.2, true, 7.5, 7.7, 12.6, 10.6, NB_COPPER, NB_ZINC, 0.0, 0.0, 0.6)
	var w := _nb_front(50.6, 20.2, 103.4, 20.2, 0.0, 1.0)
	_kquad(0.0, w, _g + 0.15, _g + 7.5, 0.05, NB_IRON)
	var n := 34
	for k in n:
		var x := w * k / n
		for r: Array in [[0.3, 3.75], [4.0, 7.35]]:
			var lit := _hash01(k * 1.9, r[0]) < 0.62
			_kquad(x + 0.05, x + w / n - 0.05, _g + r[0], _g + r[1], 0.08, NB_SHOP,
					(_nb_lit(0.6) if (k + int(r[0])) % 4 == 0 else _nb_lit(0.75)) if lit else _nb_lit(-1.0))
			# Counters and tables stand dark against the lit room.
			if lit and r[0] < 1.0 and k % 3 != 0:
				_kquad(x + 0.1, x + w / n - 0.1, _g + 0.3, _g + 1.0 + 0.5 * _hash01(k, 7.0), 0.13, NB_IRON)
		if k % 2 == 0:
			_nb_fin(x + 0.05, 0.07, 0.28, 0.1, 7.6, NB_IRON)
	_nb_band(0.0, w, 0.3, 7.5, 7.72, NB_COPPER.lightened(0.15))
	# The ends: rusted sheets, with the upper corner by the street glazed.
	for end: Array in [[50.6, -1.0], [103.4, 1.0]]:
		w = _nb_front(end[0], 6.2, end[0], 20.2, end[1], 0.0)
		var flip := _w(0.0, 0.0).distance_to(_nb_p(end[0], 6.2)) > 1.0
		for c in 6:
			for r in 3:
				var h := _hash01(c * 2.1 + end[0], r * 1.3) - 0.5
				_kquad(w * c / 6.0 + 0.03, w * (c + 1) / 6.0 - 0.03, _g + 0.3 + r * 2.4, _g + 2.64 + r * 2.4, 0.04,
						NB_COPPER.lightened(h * 0.22) if h > 0.0 else NB_COPPER.darkened(-h * 0.36))
		var c0 := 0.25 if flip else w - 2.85
		_kquad(c0 - 0.1, c0 + 2.7, _g + 4.0, _g + 7.4, 0.07, NB_IRON)
		_kquad(c0, c0 + 2.6, _g + 4.1, _g + 7.3, 0.1, NB_SHOP, _nb_lit(0.75))
	# The lane's side: sheets between broad glass doors.
	w = _nb_front(50.6, 6.2, 103.4, 6.2, 0.0, -1.0)
	for c in 18:
		var h := _hash01(c * 1.7, 3.0) - 0.5
		var col := NB_COPPER.lightened(h * 0.22) if h > 0.0 else NB_COPPER.darkened(-h * 0.36)
		_kquad(w * c / 18.0 + 0.03, w * (c + 1) / 18.0 - 0.03, _g + 4.1, _g + 7.3, 0.04, col)
		if c % 3 != 1:
			_nb_door(w * (c + 0.5) / 18.0, 1.2, 3.6, 1)
	_nb_frame()
	for q: Array in [[62.0, 15.0], [70.4, 16.4], [78.0, 15.2], [97.0, 17.6]]:
		_nb_box(q[0] - 0.17, q[0] + 0.17, q[1] - 0.17, q[1] + 0.17, 8.4, 10.7, NB_ZINC.darkened(0.2))
	for r: Array in [[84.0, 14.2], [66.0, 14.2]]:
		_nb_rooflight(r[0], r[1], 1.8, 1.1, 7.7, 10.6, 20.2, 12.6)


## The food hall: two brick gables with slatted glass to Prosta, a roof terrace behind the west one
## with a glass cube on it, and the stump of an old round brick stack at the corner.
func _nb_food_hall() -> void:
	_nb_gable(110.8, 126.2, -4.6, 19.0, false, 6.5, 6.5, 117.2, 10.5, NB_BRICK, NB_ZINC.darkened(0.12))
	_nb_gable(126.2, 142.2, 12.6, 18.8, false, 6.5, 6.5, 132.4, 10.4, NB_BRICK, NB_ZINC.darkened(0.1))
	for f: Array in [[110.8, 126.2, 117.2, 19.0, 10.5], [126.2, 142.2, 132.4, 18.8, 10.4]]:
		var w := _nb_front(f[0], f[3], f[1], f[3], 0.0, 1.0)
		var flip := _w(0.0, 0.0).distance_to(_nb_p(f[0], f[3])) > 1.0
		var ridge: float = w - (f[2] - f[0]) if flip else f[2] - f[0]
		var n := 12
		for k in n:
			var x0 := 0.5 + (w - 1.0) * k / n
			var x1 := 0.5 + (w - 1.0) * (k + 1) / n
			var mid := (x0 + x1) * 0.5
			var roof: float = lerpf(6.5, f[4], mid / ridge) if mid < ridge else lerpf(f[4], 6.5, (mid - ridge) / (w - ridge))
			_kquad(x0, x1, _g + 0.1, _g + roof - 0.75, 0.05, NB_IRON)
			_kquad(x0 + 0.06, x1 - 0.06, _g + 0.3, _g + 3.6, 0.08, NB_SHOP, _nb_lit(0.6) if k % 4 != 2 else _nb_lit(-1.0))
			# Over the shop glass the panes stand behind brick slats.
			var y := 3.9
			while y < roof - 1.1:
				_kquad(x0 + 0.06, x1 - 0.06, _g + y, _g + minf(y + 0.42, roof - 0.85), 0.08, NB_SHOP, _nb_lit(0.75) if k % 3 != 1 else _nb_lit(-1.0))
				y += 0.62
	# The brick side to the rolling hall, with its courses.
	var side := _nb_front(110.8, -4.6, 110.8, 19.0, -1.0, 0.0)
	for k in 5:
		_nb_door(side * (k + 0.5) / 5.0, 1.1, 3.1, 2)
	_nb_band(0.0, side, 0.08, 3.9, 4.15, NB_BRICK.darkened(0.2))
	# The terrace, its rail, and the cube.
	_nb_box(126.2, 142.4, -5.6, 12.6, -1.0, 7.6, NB_BRICK, NB_DECK)
	side = _nb_front(126.2, -5.6, 142.4, -5.6, 0.0, -1.0)
	for k in 4:
		_nb_door(side * (k + 0.5) / 4.0, 1.4, 3.3, 2)
	side = _nb_front(110.8, -4.6, 126.2, -4.6, 0.0, -1.0)
	for k in 4:
		_nb_door(side * (k + 0.5) / 4.0, 1.4, 3.3, 2)
	side = _nb_front(142.4, -5.6, 142.4, 12.6, 1.0, 0.0)
	for k in 5:
		_nb_door(side * (k + 0.5) / 5.0, 1.2, 3.1, 2)
	_nb_frame()
	kit_terrace_rail(_nb_rect(126.6, 142.2, -5.4, 12.4), _g + 7.6, 1.05, NB_GLASS_SMOKE, NB_IRON)
	var cube := _nb_rect(132.4, 141.8, 1.2, 8.8)
	for i in 4:
		var a := cube[i]
		var b := cube[(i + 1) % 4]
		var w := kit_front_out(a, b, _out(cube, a, b))
		_wall(a, b, _g + 7.6, _g + 14.0, _b, NB_IRON)
		for k in 6:
			for r in 3:
				_kquad(0.25 + (w - 0.5) * k / 6.0, 0.17 + (w - 0.5) * (k + 1) / 6.0, _g + 7.85 + r * 1.85, _g + 9.6 + r * 1.85, 0.05,
						NB_SHOP, _nb_lit(0.6))
	_nb_frame()
	_nb_box(132.1, 142.1, 0.9, 9.1, 13.7, 14.2, NB_IRON, Color("#c4a48e"))
	# Tables of the terrace bar, two umbrellas.
	for q: Array in [[128.6, -2.6], [131.4, -2.8], [134.4, -2.6], [137.6, -2.8], [128.8, 3.0], [128.8, 7.4]]:
		_nb_box(q[0] - 0.45, q[0] + 0.45, q[1] - 0.45, q[1] + 0.45, 8.3, 8.36, NB_COPING)
		for d: float in [-0.85, 0.85]:
			_nb_box(q[0] + d - 0.2, q[0] + d + 0.2, q[1] - 0.2, q[1] + 0.2, 7.6, 8.05, NB_IRON)
	for q: Array in [[130.0, -2.7], [136.0, -4.7]]:
		_umbrella(_nb_p(q[0], q[1]), 0.36, _g + 7.6, Color("#e9e2cf"))
	# The old stack's stump: a wider foot, a waist, a corbelled head.
	var c := _nb_p(109.5, 17.6)
	for s: Array in [[1.05, -0.5, 1.6], [0.88, 1.6, 4.4], [1.02, 4.4, 4.9], [0.86, 4.9, 5.6]]:
		_prism(_circle(c, s[0], 12), _g + s[1], _g + s[2], NB_BRICK.lightened(0.06), NB_BRICK.darkened(0.3), M_STONE, M_STONE)
	_collide(_circle(c, 1.05, 6))


## The brick range under Galwan's copper wall, on the plaza's north side: round-headed dark windows in
## pairs and a big arched door, one grey pitch up to the wall behind.
func _nb_brick_range() -> void:
	_nb_gable(108.0, 150.0, -22.5, -16.2, true, 8.0, 5.7, -21.9, 8.4, NB_BRICK, NB_ZINC, 0.0, 0.0, 0.3)
	var w := _nb_front(108.0, -16.2, 150.0, -16.2, 0.0, 1.0)
	_nb_band(0.0, w, 0.12, 5.0, 5.4, NB_BRICK.darkened(0.2))
	_kquad(0.0, w, _g, _g + 0.6, 0.03, NB_BRICK.darkened(0.3))
	var k := 0
	var u := 1.8
	while u < w - 1.0:
		var arch := k % 5 == 4
		var hw := 1.15 if arch else 0.55
		_arch_panel(_w(u, 0.0), _a, _b, hw + 0.12, _g + (0.05 if arch else 1.2), _g + 3.2, NB_BRICK.darkened(0.25), 0.05, M_STONE)
		_arch_panel(_w(u, 0.0), _a, _b, hw, _g + (0.05 if arch else 1.3), _g + 3.2, NB_SHOP, 0.09, _nb_lit(0.6))
		_kquad(u - 0.04, u + 0.04, _g + 1.3, _g + 3.2 + hw, 0.12, NB_IRON)
		_kquad(u - hw, u + hw, _g + 3.12, _g + 3.22, 0.12, NB_IRON)
		k += 1
		u += 2.6 if k % 5 in [0, 4] else 1.75
	_nb_frame()


## The corner house at Prosta and Żelazna: white, two rows of windows under black hoods to the street,
## a low gable to Prosta over the big mural, and the works' round copper badge above it.
func _nb_corner_house() -> void:
	_nb_gable(-9.2, 0.4, 2.8, 20.2, false, 8.0, 8.0, -4.4, 10.4, NB_WHITE, NB_ZINC.darkened(0.03), 3.6, 0.0, 0.45)
	var w := _nb_front(-9.2, 2.8, -9.2, 20.2, -1.0, 0.0)
	for k in 5:
		var u := w * (k + 0.5) / 5.0
		for y: float in [1.2, 5.0]:
			kit_casement(u, _g + y, 1.9, 0.52, NB_COPING, NB_GLASS_SMOKE, Bars.CROSS, false)
			_nb_band(u - 0.75, u + 0.75, 0.16, y - 0.24, y - 0.1, NB_IRON)
		_nb_band(u - 0.85, u + 0.85, 0.3, 7.12, 7.28, NB_IRON)
	_nb_band(0.0, w, 0.06, 4.0, 4.16, NB_WHITE.darkened(0.12))
	_kquad(0.0, w, _g, _g + 0.45, 0.03, NB_PLINTH)
	for f: Array in [[-9.2, 2.8, 0.4, 2.8, 0.0, -1.0, 3], [0.4, 2.8, 0.4, 20.2, 1.0, 0.0, 5]]:
		w = _nb_front(f[0], f[1], f[2], f[3], f[4], f[5])
		for k: int in f[6]:
			for y: float in [1.2, 5.0]:
				kit_casement(w * (k + 0.5) / float(f[6]), _g + y, 1.8, 0.5, NB_COPING, NB_GLASS_SMOKE, Bars.CROSS, true)
	_nb_mural()
	# The badge: a round of dark steel with a copper rim and the works' name in two lines.
	var c := _w(_front_w * 0.5, 0.0)
	var n := Vector3(_b.x, 0.0, _b.y)
	_mode = M_STONE
	_disc(Vector3(c.x, _g + 8.75, c.y) + n * 0.08, n, 1.05, 18, NB_COPPER.lightened(0.18))
	_disc(Vector3(c.x, _g + 8.75, c.y) + n * 0.11, n, 0.92, 18, Color("#241a17"))
	kit_face(0.1)
	kit_letters("NOR", _front_w * 0.5, _g + 8.83, 0.52, Color("#e08a55"), M_STONE_LIT)
	kit_letters("BLIN", _front_w * 0.5, _g + 8.17, 0.52, Color("#e08a55"), M_STONE_LIT)
	_nb_frame()
	for q: Array in [[-6.4, 8.8, 0.9, 1.1], [-2.0, 14.6, 1.3, 0.8], [-6.6, 13.4, 0.7, 0.7]]:
		_nb_box(q[0] - q[2], q[0] + q[2], q[1] - q[3], q[1] + q[3], 8.4, 10.9, NB_ZINC.darkened(0.2), NB_ZINC.lightened(0.1))
	_nb_box(-4.8, -4.0, 6.4, 7.2, 9.6, 11.6, NB_WHITE, NB_PLINTH)


## The mural on the corner house (an original one, in the real one's colours): the city from the air in
## blue ink, rows of little blocks, and in the middle the old works in red with its smoking stacks.
func _nb_mural() -> void:
	var w := _nb_front(-9.2, 20.2, 0.4, 20.2, 0.0, 1.0)
	_kquad(0.0, w, _g, _g + 0.9, 0.03, NB_PLINTH)
	var x0 := 0.5
	var x1 := w - 0.5
	var y0 := _g + 1.5
	var y1 := _g + 7.4
	_kquad(x0, x1, y0, y1, 0.04, Color("#bfe3ee"))
	# Rows of blocks seen from the air, each a roof and two walls, fitted into each other like tiles so
	# that no two lie over one another; every other row starts half a block to the side.
	var cell := (x1 - x0) / 9.0
	var row := 0.62
	for r in 8:
		for c in 9 + r % 2:
			var x := x0 + (c + 0.5 - 0.5 * (r % 2)) * cell
			var y := y1 - 0.75 - r * row
			var red := (r in [3, 4] and c in [3, 4, 5]) or (r == 5 and c in [4, 5])
			var tone := _hash01(r * 2.7, c * 1.9)
			var roof := Color("#f2fafc").lerp(Color("#8ccfe2"), tone) if not red else Color("#f0a08a")
			var left := Color("#4aa9c9").lerp(Color("#79c4da"), _hash01(c, r * 3.3)) if not red else Color("#d9523c")
			var right := Color("#1f7fa8") if not red else Color("#a8321f")
			if tone > 0.7 and not red:
				right = Color("#2b5f8c")
			var half := 0 if x - x0 < 0.1 else (1 if x1 - x < 0.1 else 2)
			_nb_mural_block(x, y, cell * 0.5, row, half, roof, left, right)
	for f: float in [0.4, 0.5, 0.6]:
		var x := lerpf(x0, x1, f)
		_kquad(x - 0.09, x + 0.09, y0 + 2.9, y0 + 4.4, 0.1, Color("#a8321f"))
		_kquad(x - 0.05, x + 0.4, y0 + 4.42, y0 + 4.7, 0.1, Color("#ffffff"))


## One block of the mural, drawn from above its corner: a lozenge roof and two walls. `side` 0 draws
## its right half alone, 1 its left half (the picture's edges), 2 all of it.
func _nb_mural_block(x: float, y: float, hw: float, row: float, side: int, roof: Color, left: Color, right: Color) -> void:
	var d := hw * 0.5
	var h := row - d
	var n := Vector3(_b.x, 0.0, _b.y)
	var at := func(px: float, py: float) -> Vector3:
		var p := _w(px, _face + 0.075)
		return Vector3(p.x, py, p.y)
	var none := Vector2(-1, -1)
	_mode = M_STONE
	if side != 1:
		_tri(at.call(x, y - d), at.call(x + hw, y), at.call(x, y + d), n, roof, none, none, none, -1.0)
		_quad(at.call(x, y - d - h), at.call(x + hw, y - h), at.call(x + hw, y), at.call(x, y - d), n, right)
	if side != 0:
		_tri(at.call(x, y - d), at.call(x, y + d), at.call(x - hw, y), n, roof, none, none, none, -1.0)
		_quad(at.call(x - hw, y - h), at.call(x, y - d - h), at.call(x, y - d), at.call(x - hw, y), n, left)


## A black steel pergola between two lane houses: its bars follow the houses' roofs, up to a ridge and
## down again, and hang as a slatted screen over the way in from the lane.
func _nb_pergola(u0: float, u1: float, glazed: bool) -> void:
	var n := roundi((u1 - u0) / 0.95)
	var at := func(u: float, v: float, y: float) -> Vector3:
		var p := _nb_p(u, v)
		return Vector3(p.x, _g + y, p.y)
	var keep := _no_roof
	_no_roof = true
	for k in n + 1:
		var u := lerpf(u0 + 0.2, u1 - 0.2, float(k) / n)
		_beam(at.call(u, -8.0, 7.5), at.call(u, -14.8, 10.5), 0.2, NB_IRON)
		_beam(at.call(u, -14.8, 10.5), at.call(u, -19.4, 8.6), 0.2, NB_IRON)
		_beam(at.call(u, -8.0, 7.5), at.call(u, -8.0, 4.3), 0.14, NB_IRON)
	for y: Array in [[-8.0, 7.5], [-8.0, 5.9], [-8.0, 4.4], [-14.8, 10.5]]:
		_beam(at.call(u0, y[0], y[1]), at.call(u1, y[0], y[1]), 0.18, NB_IRON)
	_no_roof = keep
	if not glazed:
		return
	# The dark glass wall at the back, lit from inside.
	var w := _nb_front(u0, -19.6, u1, -19.6, 0.0, 1.0)
	for k in roundi(w / 1.6):
		var x := w * k / roundi(w / 1.6)
		_kquad(x + 0.06, x + w / roundi(w / 1.6) - 0.06, _g + 0.2, _g + 3.4, 0.09, NB_SHOP, _nb_lit(0.6))
	_nb_frame()
