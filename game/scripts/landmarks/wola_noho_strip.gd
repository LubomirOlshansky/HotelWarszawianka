extends "res://scripts/landmarks/shared.gd"
## Between the 19. Dzielnica estate and the NOHO building site: the two finished stepped houses in
## the strip south of the site (open courts to the south, terraces stepping back on the upper
## storeys), and the old works office in the site's north-west corner. The 3D view gives the shapes;
## see docs/landmarks/specs/noho_strip.md.

const NS_AXIS := Vector2(0.942, -0.335)
const NS_BASE := 4.3
const NS_FLOOR := 3.3
## Storeys over the ground floor, and how many of them stand on the full outline.
const NS_FLOORS := 8
const NS_FULL := 3
## How far each upper storey steps back: on the street sides and the wings' ends, and in the court.
const NS_STEP := 1.75
const NS_COURT_STEP := 0.45
const NS_RIM := Color("#e2dfd6")
const NS_DECK := Color("#a8a295")
const NS_PLANT := Color("#b4b8b8")
const NS_DARK := Color("#33383c")
const NS_RAIL := Color("#90a6ac")
## The houses: [north-west corner, width, west wing, east wing (depth from the north side), wall, glass].
## A wing is [width, depth]; the north wing is NS_NORTH deep.
const NS_NORTH := 23.5
const NS_HOUSES := [
	[Vector2(-2990.0, 700.0), 72.8, [17.0, 39.8], [18.0, 38.6], Color("#8a857b"), Color("#5b6f76")],
	[Vector2(-2894.0, 666.0), 74.3, [17.0, 42.0], [18.5, 45.0], Color("#4c5257"), Color("#465b66")],
]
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


## The outline of a house with its upper storeys stepped back `steps` times. The north side stays put.
func _ns_ring(house: Array, steps: int) -> PackedVector2Array:
	var out := NS_STEP * steps
	var court := NS_COURT_STEP * steps
	var w: float = house[1]
	var west: Array = house[2]
	var east: Array = house[3]
	var x := NS_AXIS.normalized()
	var y := Vector2(-x.y, x.x)
	var ring := PackedVector2Array()
	for q: Vector2 in [Vector2(out, 0.0), Vector2(w - out, 0.0), Vector2(w - out, east[1] - out),
			Vector2(w - east[0] + court, east[1] - out), Vector2(w - east[0] + court, NS_NORTH - court),
			Vector2(west[0] - court, NS_NORTH - court), Vector2(west[0] - court, west[1] - out), Vector2(out, west[1] - out)]:
		ring.append((house[0] as Vector2) + x * q.x + y * q.y)
	return ring


func _build_noho_strip(_site: Dictionary) -> void:
	for house: Array in NS_HOUSES:
		_ns_house(house)


func _ns_house(house: Array) -> void:
	var wall: Color = house[4]
	var glass: Color = house[5]
	var foot := kit_ccw(_ns_ring(house, 0))
	_g = _ground_under(foot)
	_mode = M_STONE
	_prism(foot, _g - 1.0, _g + NS_BASE - 0.3, NS_DARK, Color.TRANSPARENT, M_STONE)
	_collide(foot)
	pocket_rings.append(foot)
	kit_night("flats_warm")
	for i in foot.size():
		var a := foot[i]
		var b := foot[(i + 1) % foot.size()]
		var w := kit_front_out(a, b, _out(foot, a, b))
		kit_shop_band(0.7, w - 0.7, _g + 0.35, _g + 3.45, 3.8, glass.darkened(0.2))
	for floor in NS_FLOORS:
		var steps := maxi(0, floor - NS_FULL + 1)
		var ring := kit_ccw(_ns_ring(house, steps))
		var y := _g + NS_BASE + NS_FLOOR * floor
		_mode = M_STONE
		if floor == 0:
			_prism(ring, y - 0.3, _g + NS_BASE + NS_FLOOR * NS_FULL - 0.3, wall, Color.TRANSPARENT, M_STONE)
		elif floor >= NS_FULL:
			# The storey's own box; the terrace it leaves on the storey below is that one's roof.
			_cap(kit_ccw(_ns_ring(house, steps - 1)), y - 0.3, NS_DECK)
			_prism(ring, y - 0.3, y + NS_FLOOR - 0.3, wall, Color.TRANSPARENT, M_STONE)
		_ns_storey(ring, y, wall, glass, floor)
		if steps > 0:
			# White edge and glass rail of the terrace, on the outline of the storey below.
			_ns_terrace(kit_ccw(_ns_ring(house, steps - 1)), y)
	var top := _g + NS_BASE + NS_FLOOR * NS_FLOORS - 0.3
	var crown := kit_ccw(_ns_ring(house, NS_FLOORS - NS_FULL))
	_mode = M_STONE
	_cap(crown, top, NS_DECK)
	kit_roof_parapet_ring(crown, top - 0.05, top + 0.6, NS_RIM, NS_RIM.lightened(0.2), 0.3)
	_ns_plant(house, top)


## One storey: a band of glass in dark panes round the whole house, and under it a pale slab edge.
func _ns_storey(ring: PackedVector2Array, y: float, wall: Color, glass: Color, floor: int) -> void:
	kit_night("flats_warm")
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		if w < 2.4:
			continue
		kit_flat(6.3, true) # Profile: flats_warm
		var n := maxi(1, roundi((w - 0.8) / 3.4))
		var bay := (w - 0.8) / n
		_kquad(0.2, w - 0.2, y + 0.24, y + 2.78, _face + 0.045, NS_DARK)
		for k in n:
			var u := 0.4 + bay * (k + 0.5)
			var half := bay * 0.5 - (0.55 if (k + floor) % 3 == 0 else 0.12)
			_kquad(u - half, u + half, y + 0.36, y + 2.66, _face + 0.08, glass, _lit_flat(u, y + 1.0))
		if floor < NS_FULL and floor > 0:
			_kbox(0.1, w - 0.1, _face - 0.02, _face + (0.75 if i % 2 == 1 else 0.4), y - 0.28, y + 0.06, NS_RIM.lerp(wall, 0.25))
			_kquad(0.12, w - 0.12, y + 0.06, y + 1.02, _face + (0.7 if i % 2 == 1 else 0.35), NS_RAIL)


func _ns_terrace(ring: PackedVector2Array, y: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var w := kit_front_out(a, b, _out(ring, a, b))
		# Every other side sits 3 cm lower: two tops meeting in a corner would flicker.
		_kbox(0.0, w, -0.30, 0.22, y - 0.36, y + (0.12 if i % 2 == 0 else 0.09), NS_RIM)
		# The north side does not step back: no terrace, no rail.
		if i != _ns_north(ring):
			_kquad(0.05, w - 0.05, y + 0.12, y + 0.95, 0.1, NS_RAIL)


## The index of the ring's longest side, which is always the straight north one.
func _ns_north(ring: PackedVector2Array) -> int:
	var best := 0
	for i in ring.size():
		if ring[i].distance_to(ring[(i + 1) % ring.size()]) > ring[best].distance_to(ring[(best + 1) % ring.size()]):
			best = i
	return best


## The roof is packed: air handlers, ducts and screens in rows along each wing.
func _ns_plant(house: Array, y: float) -> void:
	var inset := NS_STEP * (NS_FLOORS - NS_FULL)
	_o = house[0]
	_a = NS_AXIS.normalized()
	_b = Vector2(-_a.y, _a.x)
	_mode = M_STONE
	var w: float = house[1]
	var bars: Array[Rect2] = [Rect2(inset + 1.2, 1.4, w - inset * 2.0 - 2.4, NS_NORTH - 5.4)]
	for bar in bars:
		for i in floori(bar.size.x / 5.4):
			for j in floori(bar.size.y / 4.3):
				var kind := (i * 5 + j * 7 + i * j) % 7
				if kind == 6:
					continue
				var half: Vector2 = [Vector2(2.2, 1.0), Vector2(0.8, 1.5), Vector2(2.4, 0.45), Vector2(1.2, 1.2), Vector2(1.9, 1.6), Vector2(0.6, 0.6)][kind]
				var tall: float = [1.3, 1.0, 0.5, 0.8, 1.9, 1.5][kind]
				_lbox(bar.position.x + 5.4 * i + 2.7, bar.position.y + 4.3 * j + 2.1, half.x, half.y, y, y + tall,
						NS_PLANT.darkened(0.08 * (kind % 3)))


## The works' old office: four tall storeys, white, with rows of wide windows and a bare gable.
func _build_noho_office(site: Dictionary) -> void:
	var ring := kit_ccw(_simplify(site["zone"][0], 1.1))
	_g = _ground_under(ring)
	var top := _g + 17.5
	_prism(ring, _g - 0.8, _g + 1.0, NS_OFFICE_GABLE.darkened(0.25), Color.TRANSPARENT, M_STONE)
	_prism(ring, _g + 1.0, top, NS_OFFICE_WALL, NS_DECK, M_STONE, M_STONE)
	_parapet(ring, top, 0.5, NS_OFFICE_GABLE)
	kit_night("industrial")
	kit_plain_sides(ring, [_g + 1.6, _g + 5.7, _g + 9.8, _g + 13.9], {"h": 2.3, "hw": 1.15, "pitch": 3.1,
			"frame": Color("#8f9598"), "glass": Color("#5f7178"), "flat": 0.0, "lean": true, "lights": false})
	kit_front(ring[0], ring[1])
	var l := _local(_centre(ring))
	_lbox(l.x, l.y, 2.2, 1.6, top, top + 2.4, NS_OFFICE_GABLE)
	_collide(ring)
