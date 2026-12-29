extends "res://scripts/landmarks/shared.gd"
## Between the 19. Dzielnica estate and the NOHO building site: the three first-phase stepped houses in
## the strip south of the site (open courts to the south, terraces stepping back on the upper
## storeys), and the old works office in the site's north-west corner. The 3D view gives the shapes;
## see docs/landmarks/specs/noho_strip.md.

const NS_BASE := 4.3
const NS_FLOOR := 3.3
## Storeys over the ground floor, and how many of them stand on the full outline.
const NS_FLOORS := 8
const NS_FULL := 3
## How far an upper storey steps back on the street sides and the wings' ends.
const NS_STEP := 1.75
## How far the tall piers stand out from the ground floor's glass.
const NS_PIER := 0.74
const NS_RIM := Color("#dfdbd0")
const NS_DECK := Color("#858789")
const NS_PLANT := Color("#b4b8b8")
const NS_DARK := Color("#817e77")
const NS_RAIL := Color("#90a6ac")
## The houses, none of them in the map yet: [outline, wall, glass, deck tint]. Eight corners each, read off the
## view from above (its lean taken out with the estate's mapped houses): the straight north side
## first, then down the east wing, round the court and up the west side.
const NS_HOUSES := [
	[[Vector2(-2980.0, 703.7), Vector2(-2915.5, 681.0), Vector2(-2904.0, 715.0), Vector2(-2919.8, 720.6),
			Vector2(-2924.6, 706.9), Vector2(-2956.4, 718.1), Vector2(-2951.4, 732.2), Vector2(-2969.0, 738.4)],
			Color("#aaa395"), Color("#63777d"), 0.0],
	[[Vector2(-2891.5, 672.0), Vector2(-2823.5, 648.8), Vector2(-2812.6, 683.0), Vector2(-2829.3, 688.7),
			Vector2(-2834.0, 675.0), Vector2(-2866.5, 686.2), Vector2(-2861.8, 698.0), Vector2(-2880.5, 704.5)],
			Color("#ada79d"), Color("#657881"), 0.05],
	[[Vector2(-3046.0, 750.4), Vector2(-3005.4, 720.9), Vector2(-2983.5, 734.7), Vector2(-2997.0, 746.7),
			Vector2(-3004.0, 738.0), Vector2(-3022.2, 751.2), Vector2(-3023.4, 764.7), Vector2(-3042.5, 775.0)],
			Color("#a39e93"), Color("#62767d"), -0.06],
]
## How far each side of a house steps back per storey, in the corners' order: the north side stands
## straight, the court's three sides give a little.
const NS_STEPS := [0.0, 1.0, 1.0, 0.27, 0.27, 0.27, 1.0, 1.0]
const NS_OFFICE_AT := Vector2(-3076.0, 602.0)
const NS_OFFICE_WALL := Color("#dedbd0")
const NS_OFFICE_GABLE := Color("#c9c2b2")


func _find_wola_noho_strip() -> void:
	var rings: Array = []
	for house: Array in NS_HOUSES:
		var ring := _ns_ring(house, 0)
		rings.append(ring)
		# The laser scan's self-sown trees from before the houses.
		tree_free.append([ring, 1.0, _box_of([ring]).grow(1.0)])
	_add_site("noho_strip", rings)
	if not sites.is_empty() and sites[-1]["key"] == "noho_strip":
		sites[-1]["quiet"] = true  # the building site next door has the card
		sites[-1]["builder"] = &"_build_noho_strip"
	var office := _tallest_at(NS_OFFICE_AT)
	if office.is_empty():
		return
	_add_site("noho_office", [office])
	if not sites.is_empty() and sites[-1]["key"] == "noho_office":
		sites[-1]["quiet"] = true
		sites[-1]["builder"] = &"_build_noho_office"


## The outline of a house with its upper storeys stepped back `steps` times: every side moves in by
## its own share, the corners are where the moved sides meet.
func _ns_ring(house: Array, steps: int) -> PackedVector2Array:
	var ring := PackedVector2Array(house[0] as Array)
	if steps == 0:
		return ring
	var n := ring.size()
	var moved := PackedVector2Array()
	for i in n:
		var before := ring[(i + n - 1) % n]
		var at := ring[i]
		var after := ring[(i + 1) % n]
		var p := before - _out(ring, before, at) * NS_STEP * steps * float(NS_STEPS[(i + n - 1) % n])
		var q := at - _out(ring, at, after) * NS_STEP * steps * float(NS_STEPS[i])
		var corner: Variant = Geometry2D.line_intersects_line(p, at - before, q, after - at)
		moved.append(corner if corner != null else q)
	return moved


func _build_noho_strip(_site: Dictionary) -> void:
	for house: Array in NS_HOUSES:
		_ns_house(house)


func _ns_house(house: Array) -> void:
	var wall: Color = house[1]
	var glass: Color = house[2]
	var tone: float = house[3]
	var deck := NS_DECK.lightened(tone) if tone >= 0.0 else NS_DECK.darkened(-tone)
	var foot := kit_ccw(_ns_ring(house, 0))
	_g = _ground_under(foot)
	_mode = M_STONE
	_prism(foot, _g - 1.0, _g + NS_BASE - 0.3, NS_DARK, Color.TRANSPARENT, M_STONE)
	# The car stops at the tall piers, which stand proud of the dark ground floor. In short pieces: the
	# ground along one side rises and falls by metres, and each piece's foot is on the ground at its ends.
	var line := PackedVector2Array()
	var piers_line := _ring_out(foot, NS_PIER)
	for i in piers_line.size():
		var from := piers_line[i]
		var to := piers_line[(i + 1) % piers_line.size()]
		var pieces := ceili(from.distance_to(to) / 5.0)
		for k in pieces:
			line.append(from.lerp(to, float(k) / pieces))
	_collide(line)
	pocket_rings.append(foot)
	kit_night("flats_warm")
	for i in foot.size():
		var a := foot[i]
		var b := foot[(i + 1) % foot.size()]
		var w := kit_front_out(a, b, _out(foot, a, b))
		kit_shop_band(0.7, w - 0.7, _g + 0.35, _g + 3.45, 3.8, glass.darkened(0.2))
		if w >= 8.0:
			var piers := maxi(2, roundi(w / 5.2))
			var axes: Array = []
			for k in piers:
				axes.append(lerpf(0.74, w - 0.74, float(k) / (piers - 1)))
			kit_pier_slots(axes, _g, _g + NS_BASE + 2.0 * NS_FLOOR, 0.50, NS_PIER, NS_RIM, false)
	for floor in NS_FLOORS:
		var steps := maxi(0, floor - NS_FULL + 1)
		var ring := kit_ccw(_ns_ring(house, steps))
		var below := kit_ccw(_ns_ring(house, maxi(0, steps - 1)))
		var y := _g + NS_BASE + NS_FLOOR * floor
		_mode = M_STONE
		if floor == 0:
			_prism(ring, y - 0.3, _g + NS_BASE + NS_FLOOR * NS_FULL - 0.3, wall, Color.TRANSPARENT, M_STONE)
		elif floor >= NS_FULL:
			# The storey's own box; the terrace it leaves on the storey below is that one's roof.
			_cap(below, y - 0.3, deck)
			_prism(ring, y - 0.3, y + NS_FLOOR - 0.3, wall, Color.TRANSPARENT, M_STONE)
		_ns_storey(ring, y, glass, floor)
		_ring_slab(below, y - 0.62, y + 0.18, 0.45, NS_RIM)
		if steps > 0:
			_ns_terrace(below, y + 0.18)
	var top := _g + NS_BASE + NS_FLOOR * NS_FLOORS - 0.3
	var crown := kit_ccw(_ns_ring(house, NS_FLOORS - NS_FULL))
	_mode = M_STONE
	_cap(crown, top, deck)
	kit_roof_parapet_ring(kit_ccw(crown), _ring_out(kit_ccw(crown), -0.3), top, top, top + 0.8,
			NS_RIM, NS_RIM.lightened(0.2), true)
	_ns_plant(crown, top)


## One storey: a band of glass in dark panes round the whole house, and under it a pale slab edge.
func _ns_storey(ring: PackedVector2Array, y: float, glass: Color, floor: int) -> void:
	kit_night("flats_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		if w < 2.4:
			continue
		kit_flat(6.3, true, 0.35) # Profile: flats_warm
		var n := maxi(1, roundi((w - 0.8) / 3.4))
		var bay := (w - 0.8) / n
		_kquad(0.2, w - 0.2, y + 0.23, y + 2.62, _face + 0.045, NS_DARK)
		for k in n:
			var u := 0.4 + bay * (k + 0.5)
			var half := bay * 0.5 - (0.55 if (k + floor) % 3 == 0 else 0.12)
			_kquad(u - half, u + half, y + 0.33, y + 2.55, _face + 0.08, glass, _lit_flat(u, y + 1.0))
		if floor < NS_FULL:
			_kquad(0.16, w - 0.16, y + 0.18, y + 1.02, 0.34, NS_RAIL)


func _ns_terrace(ring: PackedVector2Array, y: float) -> void:
	var north := _ns_north(ring)
	for i in ring.size():
		if i == north:
			continue
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		_kquad(0.08, w - 0.08, y, y + 0.83, 0.29, NS_RAIL)


## The index of the ring's longest side, which is always the straight north one.
func _ns_north(ring: PackedVector2Array) -> int:
	var best := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[best].distance_to(ring[(best + 1) % ring.size()]):
			best = i
	return best


## The roof is packed: air handlers, ducts and screens in rows, wherever one stands clear of the edge.
func _ns_plant(ring: PackedVector2Array, y: float) -> void:
	var north := _ns_north(ring)
	var a := ring[north]
	var b := ring[(north + 1) % ring.size()]
	kit_front_out(a, b, _out(ring, a, b))
	_mode = M_STONE
	var room := _largest(Geometry2D.offset_polygon(ring, -0.9, Geometry2D.JOIN_MITER))
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in ring:
		lo = lo.min(_local(q))
		hi = hi.max(_local(q))
	# Start on the unstepped north spine, then follow the depth where the wings have room.
	for offset: float in [3.1, 7.3, 11.5]:
		var v := hi.y - offset
		var start := INF
		var cells := floori((hi.x - lo.x) / 4.7)
		for i in range(cells + 1):
			var u := lo.x + i * 4.7
			var fits := i < cells
			for p in _rect(u + 2.35, v, 2.35, 1.38):
				fits = fits and Geometry2D.is_point_in_polygon(p, room)
			if fits:
				start = minf(start, u)
				_lbox(u + 2.35, v + 0.43, 1.83, 0.92, y, y + (1.45 if i % 4 == 0 else 0.92), NS_PLANT)
			elif is_finite(start):
				_lbox((start + u) * 0.5, v - 0.84, (u - start) * 0.5 - 0.4, 0.46, y, y + 0.56,
						NS_PLANT.darkened(0.22))
				start = INF


## The works' old office: four tall storeys, white, with rows of wide windows and a bare gable.
func _build_noho_office(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 1.1))
	_g = _ground_under(ring)
	var top := _g + 17.5
	_prism(ring, _g - 0.8, _g + 1.0, NS_OFFICE_GABLE.darkened(0.25), Color.TRANSPARENT, M_STONE)
	_prism(ring, _g + 1.0, top, NS_OFFICE_WALL, Color("#a8a295"), M_STONE, M_STONE)
	_parapet(ring, top, 0.5, NS_OFFICE_GABLE)
	kit_night("industrial")
	kit_plain_sides(ring, [_g + 1.6, _g + 5.7, _g + 9.8, _g + 13.9], {"h": 2.3, "hw": 1.15, "pitch": 3.1,
			"frame": Color("#8f9598"), "glass": Color("#5f7178"), "flat": 0.0, "lean": true, "lights": false})
	kit_front(ring[0], ring[1])
	var l := _local(_centre(ring))
	_lbox(l.x, l.y, 2.2, 1.6, top, top + 2.4, NS_OFFICE_GABLE)
	_collide(ring)
