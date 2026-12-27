extends "res://scripts/landmarks/shared.gd"
## Arkadka at rondo Radosława. World plan in metres from the LoD2 roof grid, with the
## smaller folds and roof equipment from the top and orbit views. See specs/arkadia.md.
const SpireMotion := preload("res://scripts/spire_motion.gd")
const ARKADIA_TOWER := Vector2(-2779.0, -2466.0)
const ARKADIA_R := 29.5                                # the entrance arc round the plaza (OSM)
const ARKADIA_ARC := Vector2(-104.0, 4.0)             # its ends, degrees round the fountain
const ARKADIA_FOUNTAIN := Vector2(-2761.0, -2443.0)   # OSM's fountain, the plaza's middle
const ARKADIA_ROTUNDA := Vector2(-2720.0, -2429.0)
const ARKADIA_SIGN := Vector2(-2797.0, -2361.0)       # the big letters on the lawns' flowerbed, towards the rondo
# Plaza sandstone and awnings from map_414058913360175, brick from the east and avenue.
const ARKADIA_STONE := Color("#cbb38e")
const ARKADIA_BRICK := Color("#bd806b")
const ARKADIA_RENDER := Color("#e2cfaa")
const ARKADIA_STEEL := Color("#2b3035")
const ARKADIA_BED := Color("#a3a198")
const ARKADIA_DUCT := Color("#b9bcbc")
const ARKADIA_DARK := Color("#2d3a44")
const ARKADIA_YELLOW := Color("#f2c230")
# Broad planted fields and zinc decks in the overhead view.
const SEDUM := Color("#6c6759")
const SEDUM_PATCHES: Array[Color] = [Color("#696d56"), Color("#74665a"), Color("#737059")]
const ZINC := Color("#bbbcb9")
const GLASS := Color("#3d586f")
const FAN := 28.6
const MAIN := 20.7
const CAPS: Array[float] = [24.6, 25.0, 26.8, 26.5]
const ARKADIA_RED := Color(1.0, 0.18, 0.22)
const ARKADIA_WHITE := Color(0.97, 0.97, 1.0)


func _find_arkadia() -> void:
	var outline := _landmark("Westfield Arkadia")
	if outline.size() >= 3:
		_add_site("arkadia", [outline])
		# The letter sign stands on the lawns 40 m off the outline: the box reaches it, so the
		# sector that holds the sign builds the site.
		var box: Rect2 = sites[-1]["box"]
		sites[-1]["box"] = box.expand(ARKADIA_SIGN + Vector2(8.0, 8.0)).expand(ARKADIA_SIGN - Vector2(8.0, 8.0))


## `poly` less `cut`, the biggest piece (the outline stays one ring).
func _arkadia_cut(poly: PackedVector2Array, cut: PackedVector2Array) -> PackedVector2Array:
	var best := poly
	var area := -1.0
	for p: PackedVector2Array in Geometry2D.clip_polygons(poly, cut):
		if Geometry2D.is_polygon_clockwise(p) != Geometry2D.is_polygon_clockwise(poly):
			continue
		var a := absf(_area(p))
		if a > area:
			area = a
			best = p
	return best


## The two bent street lines meet at the third turret. The yard wraps down the
## west side beneath the shop signs. The south office terrace is open to the plaza.
const AVENUE: Array[Vector2] = [Vector2(-2693, -2405), Vector2(-2653, -2428),
		Vector2(-2607, -2455), Vector2(-2556, -2499)]
const YARD: PackedVector2Array = [Vector2(-2836, -2539), Vector2(-2836, -2712),
		Vector2(-2763, -2728), Vector2(-2633, -2728), Vector2(-2633, -2722),
		Vector2(-2547, -2722), Vector2(-2539, -2714), Vector2(-2539, -2650),
		Vector2(-2748, -2650), Vector2(-2748, -2634), Vector2(-2812, -2634),
		Vector2(-2812, -2627), Vector2(-2826, -2627), Vector2(-2826, -2539)]


func _build_arkadia(site: Dictionary) -> void:
	var raw: PackedVector2Array = site["zone"][0]
	var court := _circle(ARKADIA_FOUNTAIN, ARKADIA_R, 48)
	_g = _ground_under(_arkadia_cut(_simplify(raw, 1.5), court))
	var g := _g
	_mode = M_STONE
	kit_night("service")
	var block: PackedVector2Array = [Vector2(-2826, -2539), Vector2(-2826, -2627),
			Vector2(-2812, -2627), Vector2(-2812, -2634), Vector2(-2748, -2634),
			Vector2(-2748, -2650), Vector2(-2539, -2650), Vector2(-2539, -2520),
			Vector2(-2545, -2517), Vector2(-2542, -2512), AVENUE[3], AVENUE[2],
			AVENUE[1], AVENUE[0], Vector2(-2698, -2402), Vector2(-2706, -2417),
			Vector2(-2719, -2425), Vector2(-2725, -2438), Vector2(-2732, -2438),
			Vector2(-2752, -2461), Vector2(-2778, -2471), Vector2(-2787, -2471),
			Vector2(-2787, -2478), Vector2(-2838, -2478), Vector2(-2840, -2485),
			Vector2(-2840, -2539)]
	block = _arkadia_cut(block, court)
	_prism(block, g - 0.5, g + MAIN, ARKADIA_BRICK, SEDUM, M_STONE, M_STONE)
	_prism(YARD, g - 0.5, g + 9, ARKADIA_BRICK.darkened(0.13), PAL_ROOF_PALE, M_STONE, M_STONE)
	_collide_tall(block)
	_collide_tall(YARD)
	_arkadia_north(g)
	_arkadia_centre(g)
	_arkadia_gallery(g)
	_arkadia_west(g)
	_arkadia_fan(g)
	_arkadia_avenue_roofs(g)
	_arkadia_yard(g)
	# The plaza is about 7.5 m above the north road. Keep the shop doors
	# and awnings on that terrace while the roofs share the laser datum.
	var plaza: float = map.terrain_height(ARKADIA_FOUNTAIN.x, ARKADIA_FOUNTAIN.y)
	_arkadia_fronts(g, plaza)
	_arkadia_returns(g, plaza)
	_arkadia_entrance(g, plaza)
	_arkadia_rotunda(g, plaza)
	_arkadia_tower(g)
	_arkadia_plaza()


## Each pair of corners comes from a level change on the 1 m roof grid.
func _arkadia_slab(x0: float, z0: float, x1: float, z1: float, base: float, top: float,
		wall: Color, roof: Color) -> void:
	_prism(_box_poly(Rect2(x0, z0, x1 - x0, z1 - z0)), base, top, wall, roof, M_STONE, M_STONE)


func _arkadia_north(g: float) -> void:
	var brick := ARKADIA_BRICK
	var pale := PAL_ROOF_GRAVEL
	var west: PackedVector2Array = [Vector2(-2826, -2698), Vector2(-2732, -2698),
			Vector2(-2732, -2650), Vector2(-2748, -2650), Vector2(-2748, -2634),
			Vector2(-2812, -2634), Vector2(-2812, -2627), Vector2(-2826, -2627)]
	_prism(west, g + 9, g + 17, brick, pale, M_STONE, M_STONE)
	_parapet(west, g + 17, 0.65, PAL_ROOF_GREY)
	_arkadia_slab(-2732, -2706, -2715, -2650, g + 9, g + 19, brick, ZINC)
	_arkadia_slab(-2715, -2692, -2539, -2650, g + 9, g + 17.2, brick, pale.lightened(0.09))
	_arkadia_slab(-2572, -2706, -2539, -2692, g + 9, g + 18.2, brick, ZINC)
	_arkadia_slab(-2715, -2706, -2699, -2683, g + 9, g + 21.3, brick, PAL_ROOF_PALE)
	_arkadia_slab(-2717, -2708, -2699, -2697, g + 21.3, g + 24.8, ZINC, pale)
	_arkadia_slab(-2715, -2683, -2707, -2650, g + 17.2, g + 22, ZINC, pale)
	# The white return over the garden centre continues west over the delivery bays.
	_arkadia_slab(-2826, -2706, -2796, -2698, g + 9, g + 16.2, brick, PAL_WHITE_STONE)
	_prism(_box_poly(Rect2(-2796, -2715, 65, 17)), g + 9, g + 17.5, GLASS, PAL_WHITE_STONE,
			_arkadia_retail(), M_STONE)
	_arkadia_slab(-2789, -2710.5, -2738, -2702, g + 17.5, g + 18, PAL_ALUMINIUM, GLASS)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for k in 16:
		_lbox(-2788 + k * 3.24, -2706.25, 0.06, 4.3, g + 18, g + 18.1, PAL_ALUMINIUM)
	# Low skylights and the taller exhausts share the structural grid.
	for side in 2:
		var y := g + (17.0 if side == 0 else 17.2)
		var x := -2816 if side == 0 else -2694
		for i in (6 if side == 0 else 10):
			for j in 3:
				var z := -2687 + j * 14
				kit_shed_lantern(x + 15 * i, z, 1.45, 1.05, y, 0.62, 0, 0, PAL_GLASS_STEEL, PAL_ALUMINIUM)
			_lbox(x + 5 + 15 * i, -2656, 1.35, 3.4, y, y + 1.9, PAL_ROOF_GREY, M_STONE, PAL_WHITE_STONE)
	# Broad green band, separated beds with aligned mushroom vents.
	for i in 5:
		var x := -2704 + i * 32
		_arkadia_slab(x, -2648, x + 31.4, -2608, g + MAIN, g + 20.82, PAL_ROOF_GREY,
				SEDUM.lightened(0.045 * (i % 3)))
		for row in 3:
			for col in 3:
				var u := x + 5.0 + 10 * col
				var v := -2642.0 + 13 * row
				_lbox(u, v, 0.64, 0.64, g + 20.82, g + 21.65, PAL_DARK_STEEL, M_STONE, PAL_ALUMINIUM)
	_arkadia_patches(g + 20.88)
	_arkadia_slab(-2733, -2629, -2723, -2616, g + MAIN, g + 25, ZINC, pale)
	_arkadia_slab(-2584, -2629, -2571, -2618, g + MAIN, g + 25.2, ZINC, pale)
	_arkadia_slab(-2755, -2634, -2707, -2627, g + MAIN, g + 23.7, ZINC, PAL_PALE_CONCRETE)
	_arkadia_slab(-2716, -2650, -2707, -2634, g + MAIN, g + 23.75, ZINC, PAL_PALE_CONCRETE)
	_arkadia_slab(-2755, -2627, -2748, -2579, g + MAIN, g + 23.8, ZINC, PAL_PALE_CONCRETE)


## A group of air handlers on a pale bed with a manifold and short silver feeds, no two groups
## alike: about a third of the places hold a duct run instead of a unit, sizes vary by a third.
func _arkadia_plant(u: float, v: float, y: float, count: int, pitch: float, size: float) -> void:
	var span := pitch * (count - 1)
	_lbox(u + span * 0.5, v, span * 0.5 + 1.8, size + 0.6, y, y + 0.22, ARKADIA_BED)
	_lbox(u + span * 0.5, v - size + 0.2, span * 0.5 + 1, 0.32, y + 0.22, y + 1, PAL_ALUMINIUM)
	for i in count:
		var x := u + i * pitch
		var luck := _hash01(x, v)
		if luck < 0.34 and count > 2:
			_lbox(x, v + 0.4, 0.4, size - 0.8, y + 0.22, y + 1.0, ARKADIA_DUCT)
			_lbox(x + pitch * 0.3, v + size * (0.4 + luck), pitch * 0.32, 0.36, y + 0.3, y + 1.09, ARKADIA_DUCT)
			continue
		var h := y + 1.45 + 1.0 * _hash01(v, x)
		var wide := 1.05 + 0.7 * luck
		var deep := (size - 1.0) * (0.68 + 0.32 * _hash01(x, x))
		_lbox(x, v + 0.8, wide, deep, y + 0.22, h, PAL_ROOF_PALE if i % 3 else ARKADIA_DUCT, M_STONE, PAL_ALUMINIUM)
		_lbox(x, v - size + 1.1, 0.42, 0.7, y + 0.22, y + 1.18, ZINC)
		_lbox(x, v + 1.3, wide * 0.6, minf(1.1, deep * 0.6), h, h + 0.15, PAL_ROOF_GREY)


func _arkadia_centre(g: float) -> void:
	var y := g + 34
	_arkadia_slab(-2748, -2579, -2635, -2531, g + MAIN, y, PAL_ALUMINIUM, ZINC.lightened(0.1))
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	kit_roof_parapet(Rect2(-2748, -2579, 113, 48), y, y, y + 0.7, PAL_ROOF_PALE, PAL_ALUMINIUM)
	# Zinc seams run north–south. The silver pipes rise off the feet of the
	# equipment and turn across the gaps between pairs of handlers.
	for i in 26:
		_lbox(-2745 + i * 4.2, -2555, 0.07, 23.4, y, y + 0.08, PAL_ROOF_PALE)
	for j in 4:
		var z := -2569.5 + j * 8.8
		for k in 3:
			var x := -2741 + k * 36 + (j % 2) * 2
			_arkadia_plant(x, z, y, 5, 7.2, 3.1)
			kit_face(z - 0.45)
			for duct in [0, 2, 4]:
				kit_bent_duct(x + duct * 7.2 - 3, y, 2.4, 1.56, 0.33, PAL_ALUMINIUM)
	kit_face(0)
	# The triangular plant terraces between hall and fan descend in three steps.
	for row: Array in [
			[28.2, [[-2748, -2531],[-2682, -2531],[-2682, -2515],[-2676, -2515],[-2676, -2503],[-2700, -2490]]],
			[25.1, [[-2682, -2531],[-2643, -2531],[-2643, -2520],[-2676, -2503],[-2676, -2515],[-2682, -2515]]]]:
		_prism(_lpoly(row[1]), g + MAIN, g + float(row[0]), PAL_ROOF_PALE, PAL_ROOF_GRAVEL, M_STONE, M_STONE)
	_arkadia_plant(-2727, -2526, g + 28.2, 8, 5.5, 3.4)
	_arkadia_plant(-2709, -2517, g + 28.2, 5, 5.2, 3.3)
	_arkadia_plant(-2678, -2525, g + 25.1, 6, 5.7, 3.7)
	_arkadia_plant(-2671, -2516, g + 25.1, 3, 5.7, 3.1)


## The glazed street has two transverse, pointed bays. The far elbow turns south
## into a bank of alternating triangular glass and silver folds.
func _arkadia_gallery(g: float) -> void:
	kit_night("glass_lantern")
	var y := g + 23
	_arkadia_slab(-2748, -2604, -2587, -2587, g + MAIN, y, PAL_WHITE_STONE, PAL_ROOF_GREY)
	_arkadia_slab(-2748, -2587, -2635, -2579, g + MAIN, g + 24.8, PAL_ROOF_PALE, PAL_ROOF_GRAVEL)
	_arkadia_slab(-2635, -2585, -2620, -2573, g + MAIN, g + 25, ZINC, PAL_ROOF_GRAVEL)
	for span: Vector2 in [Vector2(-2747, -2708), Vector2(-2699, -2636), Vector2(-2627, -2587)]:
		kit_glass_vault(Vector2(span.x, -2595), Vector2(span.y, -2595), y, 6.7, 2.4,
				roundi((span.y - span.x) / 3.0), GLASS, PAL_WHITE_STONE)
	for x in [-2703, -2631]:
		var point := Vector2(x, -2595)
		var leaf := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16
			leaf.append(point + Vector2(6.6 * cos(a), 12 * sin(a) * (1.0 - 0.38 * absf(cos(a)))))
		_prism(leaf, g + MAIN, g + 25.5, PAL_ALUMINIUM, Color.TRANSPARENT, M_STONE)
		_mode = M_GLASS_ROOF
		_frustum(leaf, g + 25.5, _ring_out(leaf, -1.4), g + 27.2, GLASS, GLASS)
		_mode = M_STONE
		_parapet(leaf, g + 25.5, 0.2, PAL_WHITE_STONE)
	# Quarter of a shallow glass bowl at the western bend. Three concentric
	# courses with increasing slopes, on a pale curved curb.
	var hub := Vector2(-2755, -2578)
	var arc := PackedVector2Array([hub])
	for i in 17:
		arc.append(hub + Vector2.from_angle(PI + PI * i / 32.0) * 22)
	_prism(arc, g + MAIN, g + 22.6, PAL_PALE_CONCRETE, Color.TRANSPARENT, M_STONE)
	var radii := [0.0, 9.0, 16.5, 22.0]
	var levels := [22.6, 23.1, 24.4, 26.8]
	for i in 16:
		var a := Vector2.from_angle(PI + PI * i / 32.0)
		var b := Vector2.from_angle(PI + PI * (i + 1) / 32.0)
		for j in 3:
			var p := _arkadia_xyz(hub + a * radii[j], g + levels[j])
			var q := _arkadia_xyz(hub + b * radii[j], g + levels[j])
			var r := _arkadia_xyz(hub + b * radii[j + 1], g + levels[j + 1])
			var s := _arkadia_xyz(hub + a * radii[j + 1], g + levels[j + 1])
			_arkadia_fold(p, r, s, true, PAL_PATINA_COPPER)
			if j > 0:
				_arkadia_fold(p, q, r, true, PAL_PATINA_COPPER)
			if i == 0 or i == 15:
				var lo := p if i == 0 else q
				var hi := s if i == 0 else r
				var outer := Vector3(hi.x, g + 22.6, hi.z)
				var toe := Vector3(lo.x, g + 22.6, lo.z)
				# South cheek faces +z. The east cheek faces the walk (+x).
				if i == 0:
					_arkadia_fold(lo, hi, outer, false, PAL_ALUMINIUM)
					if j > 0:
						_arkadia_fold(lo, outer, toe, false, PAL_ALUMINIUM)
				else:
					_arkadia_fold(hi, lo, outer, false, PAL_ALUMINIUM)
					if j > 0:
						_arkadia_fold(outer, lo, toe, false, PAL_ALUMINIUM)
			if i % 2 == 0:
				_beam(p.lerp(s, 0.19) if j == 0 else p, s, 0.23, PAL_ALUMINIUM)
			if j == 2:
				_beam(r, s, 0.48, PAL_ALUMINIUM)
				_mode = M_STONE
				_wall(hub + a * 22, hub + b * 22, g + 22.6, g + 26.8, (a + b).normalized(), PAL_ALUMINIUM)
	_arkadia_slab(-2587, -2590, -2565, -2549, g + MAIN, g + 23.2, PAL_ALUMINIUM, PAL_ROOF_PALE)
	for i in 4:
		var z := -2590 + i * 10.25
		var peak := Vector3(-2576, g + 27.4, z + 5.125)
		var start := Vector3(-2576, g + 23.2, z)
		var end := Vector3(-2576, g + 23.2, z + 10.25)
		for d in [-1, 1]:
			var a := start + Vector3(d * 11, 0, 0)
			var b := end + Vector3(d * 11, 0, 0)
			var lip := (a + b) * 0.5 + Vector3.UP * 2.5
			_arkadia_fold(a, start, peak, d == 1, GLASS)
			_arkadia_fold(b, end, peak, d == -1, GLASS)
			_arkadia_fold(a, lip, peak, d == -1, GLASS)
			_arkadia_fold(b, lip, peak, d == 1, GLASS)
			_arkadia_fold(a if d < 0 else b, b if d < 0 else a, lip, false, PAL_ALUMINIUM)
			_beam(a, peak, 0.32, PAL_WHITE_STONE)
			_beam(b, peak, 0.32, PAL_WHITE_STONE)
	for z in [-2594, -2545]:
		var ring := _circle(Vector2(-2572, z), 4.7, 12)
		_prism(ring, g + MAIN, g + 25.35, PAL_ALUMINIUM, GLASS, M_STONE, M_GLASS_ROOF)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for z in [-2577, -2566, -2555]:
		_arkadia_plant(-2616, z, g + MAIN, 5, 5.6, 3.5)
	for x in [-2739, -2580, -2566]:
		_arkadia_plant(x, -2611, g + 20.82 if x > -2704 else g + MAIN, 3, 4.1, 3)


static func _arkadia_xyz(at: Vector2, y: float) -> Vector3:
	return Vector3(at.x, y, at.y)


func _arkadia_fold(a: Vector3, b: Vector3, c: Vector3, glazed: bool, tint: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	var uv := Vector2(-1, -1)
	_mode = M_GLASS_ROOF if glazed else M_STONE
	_tri(a, b, c, -n if n.y < 0 else n, tint if glazed else PAL_PALE_CONCRETE, uv, uv, uv, -1.0)
	_mode = M_STONE


func _arkadia_west(g: float) -> void:
	var y := g + MAIN
	_arkadia_slab(-2784, -2578, -2755, -2490, y, g + 21.3, PAL_ALUMINIUM, PAL_ROOF_PALE)
	_arkadia_slab(-2789, -2602, -2784, -2527, y, g + 23.7, PAL_ALUMINIUM, ZINC)
	_arkadia_slab(-2826, -2603, -2789, -2598, y, g + 23.6, PAL_ALUMINIUM, ZINC)
	_arkadia_slab(-2826, -2581, -2789, -2575, y, g + 23.65, PAL_ALUMINIUM, ZINC)
	_arkadia_slab(-2826, -2533, -2789, -2527, y, g + 23.75, PAL_ALUMINIUM, ZINC)
	_arkadia_slab(-2826, -2603, -2815, -2586, y, g + 28, ARKADIA_BRICK, ZINC)
	_arkadia_slab(-2826, -2596, -2818, -2585, g + 28, g + 31, ARKADIA_BRICK, PAL_ROOF_GREY)
	var dome := Vector2(-2769, -2534)
	_prism(_circle(dome, 12.2, 24), g + 21.3, g + 24, ZINC, ZINC, M_STONE, M_STONE)
	_mode = M_GLASS_ROOF
	_frustum(_circle(dome, 11.4, 24), g + 24, _circle(dome, 7.4, 24), g + 26.5, GLASS)
	_mode = M_STONE
	_cap(_circle(dome, 7.4, 24), g + 26.5, PAL_ROOF_GRAVEL)
	_prism(_circle(dome, 1.5, 10), g + 26.5, g + 27.7, PAL_DARK_STEEL, ZINC, M_STONE, M_STONE)
	for z in [-2567, -2557]:
		var lens := _circle(Vector2.ZERO, 1, 16)
		var inner := lens.duplicate()
		for i in lens.size():
			inner[i] = Vector2(-2769, z) + lens[i] * Vector2(4.2, 1.65)
			lens[i] = Vector2(-2769, z) + lens[i] * Vector2(7.8, 2.85)
		_prism(lens, g + 21.3, g + 21.8, PAL_ALUMINIUM, Color.TRANSPARENT, M_STONE)
		_mode = M_GLASS_ROOF
		_frustum(lens, g + 21.8, inner, g + 23.6, GLASS, GLASS)
		_mode = M_STONE
	kit_glass_vault(Vector2(-2770, -2519), Vector2(-2770, -2493), g + 21.3, 5.6, 3.6, 9, GLASS, PAL_ALUMINIUM)
	_arkadia_slab(-2839, -2527, -2789, -2479, y, g + 21.15, PAL_ROOF_DARK, PAL_ROOF_GREY)
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for i in 4:
		_arkadia_plant(-2833 + i % 2 * 2, -2520 + 11 * i, g + 21.15, 7, 5.9, 3.8)
	_arkadia_plant(-2811, -2592, y, 4, 5.2, 3.7)
	_arkadia_plant(-2818, -2585, y, 5, 5.2, 2.6)
	_arkadia_plant(-2815, -2543, y, 4, 6, 3.2)
	_arkadia_plant(-2798, -2562, y, 2, 5, 3.2)
	for x in [-2818, -2806]:
		_lbox(x, -2559, 0.58, 13, y, y + 1.2, PAL_ALUMINIUM)
	_lbox(-2812, -2572, 6.6, 0.6, y, y + 1.28, ZINC)


## The fan starts square to the curved entrance and splays into the terrace
## below the big hall. Its outer rim bends round the bank of air handlers.
func _arkadia_fan(g: float) -> void:
	var y := g + FAN
	var edge: PackedVector2Array = [Vector2(-2751, -2529), Vector2(-2737, -2524),
			Vector2(-2724, -2518), Vector2(-2711, -2510), Vector2(-2700, -2500),
			Vector2(-2691, -2488), Vector2(-2684, -2474)]
	var plan := edge.duplicate()
	for i in range(18, -1, -1):
		plan.append(ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(-104 + i * 6)) * 30.9)
	_prism(plan, g + MAIN, y, PAL_ROOF_GRAVEL, ZINC.darkened(0.06), M_STONE, M_STONE)
	for i in 7:
		var a := ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(-102 + i * 17)) * 32
		var b := edge[i].lerp(edge[3], 0.02)
		_beam(_arkadia_xyz(a, y + 0.12), _arkadia_xyz(b, y + 0.12), 0.27, PAL_ROOF_PALE)
		if i < 6:
			var start := ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(-93 + i * 17)) * 33
			var end := edge[i].lerp(edge[i + 1], 0.5)
			kit_glass_vault(start, end.move_toward(start, 1.2), y, 2.45, 2.4, 12, GLASS, PAL_ALUMINIUM, true)


## Pale service walks run inland from the square turrets. Each has its own bends
## and the four barrel lights sit between them, parallel to the avenue.
func _arkadia_avenue_roofs(g: float) -> void:
	var y := g + MAIN
	var paths := [
			[AVENUE[1], Vector2(-2687, -2489)],
			[AVENUE[2], Vector2(-2632, -2501), Vector2(-2632, -2531)],
			[AVENUE[3], Vector2(-2568, -2517), Vector2(-2588, -2506), Vector2(-2610, -2545)],
			[Vector2(-2635, -2546), Vector2(-2549, -2546), Vector2(-2549, -2591)],
			[Vector2(-2685, -2485), Vector2(-2633, -2514)],
			[Vector2(-2720, -2438), Vector2(-2668, -2466)]]
	for i in paths.size():
		var path: Array = paths[i]
		for j in path.size() - 1:
			var w := kit_front(path[j], path[j + 1])
			_lbox(w * 0.5, 0, w * 0.5 + 1.5, 3.0 if i < 4 else 2.1,
					y, g + 23.55 + i * 0.1 + j * 0.035, PAL_ROOF_PALE, M_STONE, PAL_PALE_CONCRETE)
	for run: Array in [
			[Vector2(-2676, -2478), Vector2(-2656, -2489), 7],
			[Vector2(-2654, -2490), Vector2(-2635, -2501), 6],
			[Vector2(-2625, -2510), Vector2(-2614, -2516), 5],
			[Vector2(-2604, -2523), Vector2(-2584, -2534), 7]]:
		var w := kit_front(run[0], run[1])
		_lbox(w * 0.5, 0, w * 0.5 + 0.5, 6.3, y, g + 22.55, PAL_ALUMINIUM, M_STONE, PAL_WHITE_STONE)
		kit_glass_vault(run[0], run[1], g + 22.55, 5.6, 2.5, run[2], GLASS, PAL_WHITE_STONE)
	for i in 3:
		var w := kit_front(AVENUE[i], AVENUE[i + 1])
		_lbox(w * 0.5, -13.5, w * 0.5 - 6.8, 11.5, y, y + 0.09, PAL_ROOF_GREY, M_STONE,
				SEDUM.darkened(0.07 * (2 - i)))
		_arkadia_plant(9, -12, y + 0.09, [2, 5, 3][i], 4.7, 3.4)
		_arkadia_plant(w - 17, -20, y + 0.09, 2, 5, 3.3)
		_lbox(w - 12, -12.5, 0.54, 4.3, y + 0.09, y + 1.25, PAL_ALUMINIUM)
		_lbox(w - 16, -8.5, 4.3, 0.54, y + 0.09, y + 1.4, PAL_ALUMINIUM)
	for i in 4:
		var axis := AVENUE[mini(i + 1, 3)] - AVENUE[maxi(i - 1, 0)]
		kit_front(AVENUE[i], AVENUE[i] + axis)
		var h := g + CAPS[i]
		_lbox(0, -4, 5.6, 5.9, g - 0.5, h - 1, ARKADIA_BRICK, M_STONE, PAL_DARK_STEEL)
		_lbox(0, -4, 6.5, 6.8, h - 1, h, PAL_ALUMINIUM, M_STONE, PAL_ROOF_PALE)
		_collide(_rect(0, -4, 5.6, 5.9))
	# Two raised stair heads break the otherwise long, straight east wall.
	_arkadia_slab(-2549, -2596, -2539, -2583, y, g + 25, ARKADIA_BRICK, ZINC)
	_arkadia_slab(-2549, -2576, -2539, -2559, y, g + 27.7, ARKADIA_BRICK, ZINC)


## The yard is an open apron nine metres up. Two stock sheds, tarps, timber
## packs, delivery lorries and the sloping access along the north parapet.
func _arkadia_yard(g: float) -> void:
	var y := g + 9
	kit_night("service")
	kit_front(Vector2.ZERO, Vector2.RIGHT)
	for i in 5:
		# Stock benches outside the west end of the garden lantern.
		_lbox(-2819 + i * 4.6, -2710, 1.6, 2.7, y, y + 0.75, PAL_TIMBER, M_STONE, SEDUM)
		_lbox(-2819 + i * 4.6, -2710, 1.35, 2.45, y + 0.75, y + 1.5, PAL_PATINA_COPPER.darkened(0.39))
	for x in [-2679, -2646]:
		_lbox(x, -2703, 5, 8, y, y + 3.7, PAL_ROOF_PALE)
		_gable(x - 5.2, x + 5.2, -2703, 8.2, y + 3.7, 1.5, PAL_ALUMINIUM, PAL_PALE_CONCRETE)
	for i in 5:
		for j in 3:
			var x: int = [-2693, -2669, -2657, -2635, -2626][i]
			var z := -2714 + j * 6
			_lbox(x, z, 3, 2.25, y, y + 1.25, PAL_TIMBER, M_STONE, PAL_OAK)
			_lbox(x, z, 2.92, 2.18, y + 1.25, y + 2.35, PAL_GLASS_BLUE if (i + j) % 3 == 0 else PAL_SANDSTONE)
	for x in [-2617, -2609, -2586]:
		_lbox(x, -2700, 1.27, 5.4, y + 0.5, y + 3.8, PAL_WHITE_STONE)
		_lbox(x, -2706.6, 1.27, 1.15, y + 0.45, y + 3, PAL_GLASS_BLUE, M_STONE, PAL_ALUMINIUM)
		_lbox(x, -2707.8, 1.1, 0.06, y + 1.7, y + 2.65, ARKADIA_DARK)
		for z in [-2696, -2702, -2706]:
			_lbox(x, z, 1.31, 0.52, y, y + 0.95, PAL_IRON)
	# Road end falls from the upper deck to the cut-back north-east perimeter.
	_arkadia_slab(-2633, -2728, -2603, -2722, g - 0.5, g + 5, ARKADIA_BRICK, PAL_DARK_STEEL)
	_collide(_box_poly(Rect2(-2633, -2728, 30, 6)))
	var lo := Vector2(-2603, -2725)
	var hi := Vector2(-2633, -2725)
	var w := kit_front(lo, hi)
	var a := _arkadia_xyz(_w(0, -2.9), g + 5.1)
	var b := _arkadia_xyz(_w(w, -2.9), y + 0.18)
	var across := Vector3(0, 0, -5.8)
	_quad(a, b, b + across, a + across, (b - a).cross(across).normalized() * -1, PAL_ROOF_GREY)
	_tri(a + across, b + across, Vector3(b.x, a.y, b.z) + across, Vector3.FORWARD, ARKADIA_BRICK,
			Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), -1.0)
	for off: Vector3 in [Vector3.ZERO, across]:
		_beam(a + off + Vector3.UP * 0.5, b + off + Vector3.UP * 0.5, 0.95, ARKADIA_BRICK)
		_beam(a + off + Vector3.UP, b + off + Vector3.UP, 0.14, PAL_ALUMINIUM)
	kit_stair_flight(Vector2(-2585, -2724), Vector2(-2603, -2724), g, g + 5.1, 2.8, 37,
			PAL_PALE_CONCRETE, StairSide.CLOSED, StairSide.PARAPET, 1.0, ARKADIA_BRICK, g - 0.4, 1)
	_collide(_box_poly(Rect2(-2603, -2725.8, 18, 3.2)))


## A ring sector round the fountain: radii r0..r1, angles d0..d1 (degrees, plan).
func _arkadia_sector(r0: float, r1: float, d0: float, d1: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := maxi(int((d1 - d0) / 6.0), 2)
	for i in n + 1:
		out.append(ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(lerpf(d0, d1, float(i) / n))) * r1)
	if r0 <= 0.01:
		out.append(ARKADIA_FOUNTAIN)
		return out
	for i in n + 1:
		out.append(ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(lerpf(d1, d0, float(i) / n))) * r0)
	return out


## The main entrance (photos 4, 6, 10): a curved glass wall round the plaza between four stone
## piers, three bays, each with a low canopy (planted on top) at 5 m and a deep pale cornice at
## 25 m; the name over the middle bay; behind it six glass gables fanning back over the mall.
func _arkadia_entrance(g: float, plaza: float) -> void:
	kit_night("retail")
	var r := ARKADIA_R
	var d0 := ARKADIA_ARC.x
	var d1 := ARKADIA_ARC.y
	_prism(_arkadia_sector(r - 0.4, r + 2.0, d0, d1), g - 0.5, g + FAN, GLASS, ZINC, _arkadia_retail(), M_STONE)
	# Give the three high panes a dark frame on the same chord as the glazing.
	for i in 18:
		var a := ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(d0 + 6 * i)) * (r - 0.4)
		var b := ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(d0 + 6 * (i + 1))) * (r - 0.4)
		var width := kit_front(a, b)
		kit_curtain_grid(0, width, [plaza, plaza + 4.8, plaza + 9, g + 21, g + 24.3, g + 28.4],
				1, GLASS, ARKADIA_DARK, [], _arkadia_retail(), 0.15, 0.17, true)
	var bay := (d1 - d0) / 3.0
	for k in 4:
		var dk := d0 + k * bay
		var w := rad_to_deg(1.5 / r)
		_prism(_arkadia_sector(r - 1.2, r + 2.4, dk - w, dk + w), g - 0.5, g + FAN + 0.6, ARKADIA_STONE, ARKADIA_STONE.darkened(0.1), M_STONE, M_STONE)
	for k in 3:
		var a0 := d0 + k * bay + 3.5
		var a1 := d0 + (k + 1) * bay - 3.5
		_prism(_arkadia_sector(r - 4.6, r, a0, a1), plaza + 5.0, plaza + 5.6, Color("#3a3f44"), Color("#6f9a4a"), M_STONE, M_STONE)
		_prism(_arkadia_sector(r - 5.0, r, a0, a1), g + 24.3, g + 25.6, Color("#ece9e1"), Color("#c9c7c0"), M_STONE, M_STONE)
	var mid := Vector2.from_angle(deg_to_rad((d0 + d1) * 0.5))
	var at := ARKADIA_FOUNTAIN + mid * (r - 0.9)
	# (Two words: the neon atlas holds about eleven letters a word.)
	signs.append(["ZACHODNIE", Vector3(at.x, plaza + 14.0, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.62, ARKADIA_RED])
	signs.append(["POLE", Vector3(at.x, plaza + 12.4, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.62, ARKADIA_RED])
	signs.append(["ARKADKA", Vector3(at.x, plaza + 11.0, at.y), Vector3(-mid.x, 0.0, -mid.y), 0.42, ARKADIA_WHITE])


## The sign tower (photos 2, 4, 10; street photos of 2026): a charcoal base with the big screen, a shaft of dark
## corner piers round dark louvres carrying the shops' logo panels, and the sign box on top with
## ZACHODNIE POLE over ARKADKA on all four faces, 49 m up. Square to the office wing.
func _arkadia_tower(g: float) -> void:
	var t := ARKADIA_TOWER
	_o = t
	_a = Vector2.RIGHT
	_b = Vector2.DOWN
	_lbox(0.0, 0.0, 6.0, 6.0, g - 0.5, g + 14.0, Color("#4b5056"), M_STONE, Color("#5c6166"))
	_lbox(0.0, 0.0, 5.3, 5.3, g + 14.0, g + 41.0, Color("#30353a"), M_SKIN + S_FINS / 16.0, Color("#555a5e"))
	for cu: float in [-5.3, 5.3]:
		for cv: float in [-5.3, 5.3]:
			_lbox(cu, cv, 0.75, 0.75, g + 14.0, g + 41.0, Color("#5c6166"), M_STONE, Color("#6a6f74"))
	for cu: float in [-5.0, 5.0]:
		for cv: float in [-5.0, 5.0]:
			_lbox(cu, cv, 0.25, 0.25, g + 41.0, g + 42.6, Color("#6d7174"), M_STONE)
	_lbox(0.0, 0.0, 7.6, 7.6, g + 42.6, g + 49.4, Color("#2f3338"), M_STONE, Color("#4a4f54"))
	for d: Vector2 in [Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(-1.0, 0.0)]:
		var at := t + d * 7.7
		var n3 := Vector3(d.x, 0.0, d.y)
		signs.append(["ZACHODNIE", Vector3(at.x, g + 46.3, at.y), n3, 0.72, ARKADIA_RED])
		signs.append(["POLE", Vector3(at.x, g + 44.6, at.y), n3, 0.72, ARKADIA_RED])
		signs.append(["ARKADKA", Vector3(at.x, g + 43.2, at.y), n3, 0.5, ARKADIA_WHITE])
	# Logo panels on the plaza (south) and entrance (east) faces: KARFUREK (the hypermarket's
	# parody), then where the real tower has the DIY store's green roof and the cinema's name (F's
	# night photos, 2026-11-21), the GeoBent mark over its name and the NOSE AGENCY's blue word.
	for d: Vector2 in [Vector2(0.0, 1.0), Vector2(1.0, 0.0)]:
		var n3 := Vector3(d.x, 0.0, d.y)
		var side := Vector2(-d.y, d.x)
		var at := t + d * 5.6
		var pan := PackedVector2Array([at - side * 4.4, at + side * 4.4, at + side * 4.4 + d * 0.3, at - side * 4.4 + d * 0.3])
		_prism(pan, g + 33.0, g + 37.6, Color("#3a3f44"), Color("#3a3f44"), M_STONE, M_STONE)
		var lo := at + d * 0.38
		signs.append(["KARFUREK", Vector3(lo.x, g + 34.6, lo.y), n3, 0.55, Color(0.15, 0.35, 1.0)])
		_arkadia_geobent(at + d * 0.35, side, n3, g + 29.2)
		signs.append(["GEOBENT", Vector3(lo.x, g + 25.4, lo.y), n3, 0.5, SpireMotion.GEO_BLUE])
		signs.append(["NOSE AGENCY", Vector3(lo.x, g + 20.4, lo.y), n3, 0.5, Color(0.3, 0.55, 1.0)])
	# The big screen on the base's plaza face: a dark box the screen hangs on; the screen itself,
	# the game's AROUND WARSAW promo, is arkadia_screen.gd (its own shader, built at runtime).
	# On the plaza's own ground (the mall's `g` is the lowest point under its whole outline, metres
	# below the plaza), the ground arkadia_screen.gd stands the screen on.
	var sc := t + Vector2(1.2, 6.2)
	var gs: float = map.ground_height(sc.x, sc.y + 0.65)
	_prism(PackedVector2Array([sc + Vector2(-6.7, 0.0), sc + Vector2(6.7, 0.0), sc + Vector2(6.7, 0.6), sc + Vector2(-6.7, 0.6)]),
			gs + 4.4, gs + 12.9, Color("#1c1d24"), Color("#333333"), M_STONE, M_STONE)
	_collide(_rect(0.0, 0.0, 6.0, 6.0))


## The GeoBent mark in lit panels (spire_motion.gd's LOGO, F's screenshot of geobent.pl): a flat
## open diamond, orange on its upper left and navy on its right, over an orange chevron and a navy
## one, the three layers of a stack; `at` its middle, `side` along the face, 6 m across.
func _arkadia_geobent(at: Vector2, side: Vector2, n3: Vector3, y: float) -> void:
	var orange := SpireMotion.GEO_ORANGE
	var navy := SpireMotion.GEO_BLUE
	var none := Vector2(-1, -1)
	_mode = M_LAMP
	var pt := func(u: float, v: float) -> Vector3:
		var q := at + side * u
		return Vector3(q.x, y + v, q.y)
	# The diamond: a top half (orange left, navy right) and the front half in navy.
	_tri(pt.call(-3.0, 0.0), pt.call(0.0, 0.0), pt.call(0.0, 1.6), n3, orange, none, none, none, -1.0, false)
	_tri(pt.call(0.0, 0.0), pt.call(3.0, 0.0), pt.call(0.0, 1.6), n3, navy, none, none, none, -1.0, false)
	_tri(pt.call(-3.0, 0.0), pt.call(0.0, -1.2), pt.call(0.0, 0.0), n3, navy, none, none, none, -1.0, false)
	_tri(pt.call(0.0, -1.2), pt.call(3.0, 0.0), pt.call(0.0, 0.0), n3, navy.darkened(0.2), none, none, none, -1.0, false)
	# The two chevrons under it, each a band 0.4 m thick.
	for k in 2:
		var v0 := -1.7 - k * 0.75
		var col := orange if k == 0 else navy
		_tri(pt.call(-3.0, v0 + 1.2), pt.call(0.0, v0), pt.call(-3.0, v0 + 0.8), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(-3.0, v0 + 0.8), pt.call(0.0, v0), pt.call(0.0, v0 - 0.4), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(0.0, v0), pt.call(3.0, v0 + 1.2), pt.call(3.0, v0 + 0.8), n3, col, none, none, none, -1.0, false)
		_tri(pt.call(0.0, v0), pt.call(3.0, v0 + 0.8), pt.call(0.0, v0 - 0.4), n3, col, none, none, none, -1.0, false)


## The plaza (photos 4, 5): jets in the paved fountain and the big letter sign on its plinth by
## the lawns (ZACHODNIE POLE in red over ARKADKA in white).
func _arkadia_plaza() -> void:
	# Fountain jets: a ring of eight and one in the middle.
	var f := ARKADIA_FOUNTAIN
	var fg: float = map.terrain_height(f.x, f.y)
	for k in 9:
		var p := f if k == 8 else f + Vector2.from_angle(TAU * k / 8.0) * 6.5
		_prism(_circle(p, 0.3, 6), fg, fg + (3.2 if k == 8 else 1.8), Color("#e6f3fa"), Color("#f4fbff"), M_STONE, M_STONE)
	# The letter sign: a grey plinth square to the way to the rondo.
	var s := ARKADIA_SIGN
	var sg: float = map.terrain_height(s.x, s.y)
	var face := (Vector2(-2850.0, -2295.0) - s).normalized()
	var side := Vector2(-face.y, face.x)
	var plinth := PackedVector2Array([s - side * 5.2 - face * 1.0, s + side * 5.2 - face * 1.0,
			s + side * 5.2 + face * 1.0, s - side * 5.2 + face * 1.0])
	_prism(plinth, sg - 0.3, sg + 1.9, Color("#5b5f63"), Color("#6a6e72"), M_STONE, M_STONE)
	var right := Vector2(face.y, -face.x)  # neon_signs.gd place(): the word's left-to-right
	var w1 := s + right * -1.6 + face * 0.2
	var w2 := s + right * 3.05 + face * 0.2
	signs.append(["ZACHODNIE", Vector3(w1.x, sg + 1.9, w1.y), Vector3(face.x, 0.0, face.y), 0.48, ARKADIA_RED])
	signs.append(["POLE", Vector3(w2.x, sg + 1.9, w2.y), Vector3(face.x, 0.0, face.y), 0.48, ARKADIA_RED])
	var low := s + face * 1.05
	signs.append(["ARKADKA", Vector3(low.x, sg + 0.35, low.y), Vector3(face.x, 0.0, face.y), 0.34, ARKADIA_WHITE])
	_collide(plinth)


## Retail ranks fall between the Late and Evening shop shares (0.50 and
## 0.80). The general retail profile alone leaves some bays open all night.
func _arkadia_retail(rank := 0.62) -> float:
	return pack_pane(PANE_RETAIL, rank, 0.69)


func _arkadia_fronts(g: float, plaza: float) -> void:
	# Plain metal hall, with the name on both ends and the railway face.
	for pair: Array in [[Vector2(-2748, -2579),Vector2(-2748, -2531)],
			[Vector2(-2635, -2531),Vector2(-2635, -2579)],
			[Vector2(-2635, -2579),Vector2(-2748, -2579)]]:
		var w := kit_front(pair[0], pair[1])
		kit_face(0.065)
		kit_letters("ARKADKA", w * 0.5, g + 28.2, 3.6, ARKADIA_RED, M_LAMP)
		kit_ledge(0, w, g + 33.4, 0.32, PAL_ROOF_PALE, 0.3)
	kit_night("office_rows")
	var width := kit_front(Vector2(-2838, -2478),Vector2(-2787, -2478))
	var floor_h := (g + 20 - plaza) * 0.25
	kit_curtain(0, width, plaza, g + 20, width / 17, floor_h, ARKADIA_DARK, PAL_IRON, PAL_DARK_STEEL)
	for j in 4:
		kit_ledge(0, width, plaza + floor_h * (j + 1) - 0.3, 0.33, PAL_ALUMINIUM, 0.46)
	# A black steel frame closes the front: no brick shows at its ends or top.
	for edge: Array in [[-1.2, 0.35, g - 0.5, g + 21.2], [width - 0.35, width + 1.2, g - 0.5, g + 21.2],
			[0.35, width - 0.35, g + 20.0, g + 21.2]]:
		_kbox(edge[0], edge[1], 0.0, 0.5, edge[2], edge[3], ARKADIA_STEEL)
	kit_pier_slots(kit_rhythm(0, width, [1, 1, 1, 1, 1, 1]), g, g + 19.6, 0.36, 0.5, PAL_DARK_STEEL)
	# Western return over the service lane. The short, raised sign bay divides the two runs.
	kit_night("retail")
	_arkadia_shops(Vector2(-2840, -2539), Vector2(-2840, -2485), g, 5, "NOSE AGENCY")
	_arkadia_shops(Vector2(-2826, -2627), Vector2(-2826, -2539), g, 7, "GEOBENT", 9.0)
	_arkadia_shops(Vector2(-2826, -2698), Vector2(-2826, -2627), g, 6, "KARFUREK", 9.0, 17.0)
	for i in 3:
		var a := AVENUE[i]
		var b := AVENUE[i + 1]
		_arkadia_shops(a.move_toward(b, 5.9), b.move_toward(a, 5.9), g, [4, 5, 6][i],
				["GEOBENT", "KARFUREK", "NOSE AGENCY"][i])
	for i in 4:
		var axis := (AVENUE[mini(i + 1, 3)] - AVENUE[maxi(i - 1, 0)]).normalized()
		kit_front(AVENUE[i], AVENUE[i] + axis)
		var h := g + CAPS[i]
		kit_face(1.9)
		kit_ledge(-5.6, 5.6, h - 2.5, 1.42, ARKADIA_RENDER, 0.25)
		_kquad(-4.15, 4.15, g + 8, h - 1.1, 1.99, ARKADIA_RENDER)
		kit_face(2.02)
		kit_curtain_grid(-3.5, 3.5, [g + 9, g + 12, g + 15, g + 18, h - 2.6], 3, GLASS, PAL_IRON,
				[], _arkadia_retail(0.68), 0.16, 0.13, true)
		kit_face(1.9)
		var foot: float = map.terrain_height(AVENUE[i].x, AVENUE[i].y)
		kit_curtain_grid(-3, 3, [foot + 0.3,foot + 2.9,foot + 3.7], 4, GLASS, PAL_IRON, [], _arkadia_retail(), 0.15, 0.15, true)
		kit_canopy(0, foot + 4.35, 3.3, 1.8, PAL_DARK_STEEL, ARKADIA_BRICK)
		if i == 0:
			kit_front(_w(-5.6, -9.9), _w(-5.6, 1.9))
			kit_curtain_grid(2.3, 9.5, [plaza, plaza + 2.8, plaza + 3.6], 4, ARKADIA_DARK,
					PAL_DARK_STEEL, [], _arkadia_retail(), 0.15, 0.15, true)
			kit_canopy(5.9, plaza + 4.25, 3.75, 1.5, PAL_DARK_STEEL, ARKADIA_BRICK)
			_kquad(1.6, 10.2, g + 13, h - 1.1, 0.04, ARKADIA_RENDER)
			kit_face(0.07)
			kit_curtain_grid(2.3, 9.5, [g + 13.5, g + 16, g + 18, g + 20, h - 1.3], 3, GLASS, PAL_IRON,
					[], _arkadia_retail(), 0.15, 0.15, true)
	# East sign wall, striped service fronts and the railway-side podium.
	_arkadia_back(Vector2(-2539, -2520), Vector2(-2539, -2650), g, MAIN, 12)
	_arkadia_back(Vector2(-2539, -2650), Vector2(-2539, -2706), g, 17.2, 6)
	_arkadia_back(Vector2(-2547, -2722), Vector2(-2603, -2722), g, 9, 6)
	_arkadia_back(Vector2(-2633, -2728), Vector2(-2763, -2728), g, 9, 14)
	_arkadia_back(Vector2(-2763, -2728), Vector2(-2836, -2712), g, 9, 8)
	_arkadia_back(Vector2(-2836, -2712), Vector2(-2836, -2539), g, 9, 19)
	kit_front(Vector2(-2539, -2520), Vector2(-2539, -2650))
	for u in [28, 76, 110]:
		_kbox(u - 3.7, u + 3.7, 0, 0.72, g + 5.7, g + 18.4, PAL_WHITE_STONE)
		kit_face(0.76)
		kit_letters("ARKADKA", u, g + 11.1, 1.05, ARKADIA_RED, M_LAMP)
	_kbox(81, 105, -0.1, 0.59, g + 6.3, g + 18.6, ARKADIA_BRICK.darkened(0.08))
	kit_face(0.64)
	kit_letters("KARFUREK", 93, g + 14.5, 2.4, PAL_GLASS_BLUE, M_LAMP)
	kit_letters("ZACHODNIE POLE", 93, g + 10.8, 2, ARKADIA_RED, M_LAMP)
	kit_letters("ARKADKA", 93, g + 8.1, 1.6, PAL_WHITE_STONE, M_LAMP)
	kit_night("lobby")
	for u in [47, 66]:
		_kbox(u - 2.1, u + 2.1, -0.15, 0.61, g, g + 19.4, PAL_DARK_STEEL)
		kit_stair_strip(u, g + 1, g + 19, 1.65, PAL_DARK_STEEL, GLASS, 3.6)
	# The greenhouse's rail-facing frame points north.
	kit_front(Vector2(-2731, -2715), Vector2(-2796, -2715))
	kit_pier_slots(kit_rhythm(0, 65,[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]), g + 9, g + 17.5, 0.24, 0.24, PAL_ALUMINIUM)
	kit_night("retail")


## Measured sign fields above ground glass, with pale bands crossing the pink brick.
func _arkadia_shops(a: Vector2, b: Vector2, g: float, bays: int, word: String, base := 0.0, top := MAIN) -> void:
	var width := kit_front(a, b)
	var step := width / bays
	var h := g + top
	kit_ledge(0, width, h - 2.4, 1.8, ARKADIA_RENDER, 0.22)
	kit_ledge(0, width, h - 0.6, 0.6, PAL_PALE_CONCRETE, 0.63)
	kit_shade(0, width, h - 2.4, 0.36, ARKADIA_BRICK, 0.07)
	var axes: Array[float] = []
	for i in bays:
		var u := step * i
		axes.append(u + 0.4)
		var y := g + base
		var head := minf(y + 6.4, h - 6.3)
		kit_curtain_grid(u + 0.8, u + step - 0.12, [y + 0.12, head - 1.2, head], 3, GLASS, PAL_IRON,
				[], _arkadia_retail(0.56 + 0.05 * (i % 4)), 0.17, 0.22, true)
		if base == 0:
			kit_curtain_grid(u + 1.1, u + step - 0.4, [head + 0.45, g + 9.5, g + 12.4], 3, GLASS,
					PAL_DARK_STEEL, [], _arkadia_retail(0.7), 0.16, 0.13, true)
			kit_ledge(u + 0.8, u + step, head, 0.35, ARKADIA_RENDER, 0.42)
	axes.append(width - 0.4)
	kit_pier_slots(axes, g + base, h - 2.5, 0.8, 0.52, ARKADIA_BRICK.darkened(0.12))
	_kquad(0.1, width - 0.1, h - 7.8, h - 2.9, 0.58, ARKADIA_RENDER)
	kit_face(0.63)
	kit_letters(word, width * 0.5, h - 6.6, 2.55, PAL_GLASS_BLUE if word == "KARFUREK" else ARKADIA_DARK, M_LAMP)


func _arkadia_back(a: Vector2, b: Vector2, g: float, top: float, bays: int) -> void:
	kit_night("service")
	var width := kit_front(a, b)
	var step := width / bays
	for i in bays:
		var u := step * i
		kit_intake(u + 0.65, u + step - 0.35, g + 0.25, g + (7.4 if top > 10 else 5.7), 10, PAL_DARK_STEEL)
		kit_pier_slots([u + 0.15], g - 0.2, g + top - 0.65, 0.86, 0.48, ARKADIA_BRICK.darkened(0.14))
	for i in (6 if top > 10 else 2):
		var y := g + 7.8 + (top - 9.1) * i / 5 if top > 10 else g + 6.1 + 1.6 * i
		_kquad(0, width, y, y + 0.14, 0.15, ARKADIA_RENDER)
	kit_ledge(0, width, g + top - 0.6, 0.6, ARKADIA_RENDER, 0.55)
	kit_shade(0, width, g + top - 0.6, 0.34, ARKADIA_BRICK)


## Café drum. The straight transoms, tiny square lights and summer awnings
## are particularly clear in map_414058913360175 and map_1174006579713118.
func _arkadia_rotunda(g: float, plaza: float) -> void:
	var c := ARKADIA_ROTUNDA
	var ring := _circle(c, 9.2, 16)
	_prism(ring, g - 0.5, g + 14.5, PAL_BROWN_RENDER, Color.TRANSPARENT, M_STONE)
	_prism(ring, g + 14.5, g + 20.9, ARKADIA_RENDER, PAL_ROOF_GREY, M_STONE, M_STONE)
	kit_ledge_ring(ring, g + 19.8, 1.1, PAL_PALE_CONCRETE, 1.15)
	kit_ledge_ring(ring, g + 19.3, 0.45, PAL_ROOF_DARK, 0.56)
	for j in 4:
		kit_ledge_ring(ring, g + 11.84 + j * 0.77, 0.13, ARKADIA_STONE, 0.1)
	for i in range(2, 10):
		var width := kit_front(ring[i + 1], ring[i])
		kit_curtain_grid(0.05, width - 0.05, [plaza + 0.2, plaza + 2.8, plaza + 4.0], 2, ARKADIA_DARK, PAL_IRON,
				[], _arkadia_retail(), 0.12, 0.14, true)
		kit_curtain_grid(0.22, width - 0.22, [g + 14.7, g + 17.2, g + 18.0], 2, GLASS, PAL_DARK_STEEL,
				[], _arkadia_retail(0.69), 0.11, 0.16, true)
		kit_curtain_grid(width * 0.5 - 0.58, width * 0.5 + 0.58, [g + 18.28, g + 19.19], 1, GLASS, PAL_DARK_STEEL)
		kit_cafe_awning(width * 0.5, plaza + 4.1, width - 0.06, ARKADIA_YELLOW)
	kit_front(c, c + Vector2.RIGHT)
	_arkadia_plant(-4, 1, g + 20.9, 3, 4, 3.4)
	_collide(ring)


## Corner returns face the walks. The brick step between the café and first
## turret has dark ground doors and a high pale fascia in map_6295352300490972.
func _arkadia_returns(g: float, plaza: float) -> void:
	kit_night("retail")
	var w := kit_front(Vector2(-2719, -2425), Vector2(-2706, -2417))
	_kquad(0, w, g, g + 18, 0.04, PAL_RED_BRICK)
	kit_ledge(0, w, g + 18, 2.3, ARKADIA_RENDER, 0.22)
	kit_face(0.08)
	kit_curtain_grid(w - 6, w - 0.5, [plaza + 0.2, plaza + 3.4, plaza + 4.5], 3, GLASS, PAL_IRON,
			[], _arkadia_retail(), 0.15, 0.15, true)
	kit_letters("GEOBENT", w - 3.3, g + 14.5, 0.88, PAL_WHITE_STONE, M_LAMP)
	w = kit_front(Vector2(-2706, -2417), Vector2(-2698, -2402))
	_kquad(0, w, g, g + 17.8, 0.05, PAL_RED_BRICK)
	kit_ledge(0, w, g + 17.8, 2.5, ARKADIA_RENDER, 0.24)
	kit_face(0.1)
	kit_curtain_grid(0.6, 5.7, [plaza + 0.2, plaza + 3.4, plaza + 4.5], 3, GLASS, PAL_IRON, [], _arkadia_retail(), 0.15, 0.15, true)
	# The shop name also appears above the low brick return on the high fan wall.
	w = kit_front(Vector2(-2684, -2474), ARKADIA_FOUNTAIN + Vector2.from_angle(deg_to_rad(4)) * 30.9)
	kit_front(_w(w, 0), _w(0, 0))
	kit_face(0.045)
	kit_letters("KARFUREK", w * 0.5, g + 23.1, 3.3, PAL_GLASS_BLUE, M_LAMP)
	# Service doors behind the stock on the apron, and a fence along its exposed edge.
	kit_night("service")
	kit_front(Vector2(-2572, -2692), Vector2(-2699, -2692))
	kit_depot_bays(0, 127, g + 9, g + 15.8, 14, PAL_GREY_STONE, PAL_ROOF_GREY, PAL_IRON)
	for i in [1, 2, 4, 5]:
		var a := YARD[i]
		var b := YARD[i + 1]
		w = kit_front(b, a)
		kit_ledge(0.12, w - 0.12, g + 9, 0.68, ARKADIA_BRICK, 0.26)
		_lbox(w * 0.5, 0, w * 0.5 - 0.14, 0.075, g + 9.99, g + 10.14, PAL_ALUMINIUM)
		var n := ceili(w / 4)
		for j in n:
			_lbox(w * (j + 0.5) / n, 0, 0.07, 0.07, g + 9.68, g + 10, PAL_DARK_STEEL)


## Moss, rust-red stonecrop and bare soil have grown unevenly over the planted band.
func _arkadia_patches(y: float) -> void:
	_o = Vector2.ZERO
	_mode = M_STONE
	for i in 30:
		var middle := Vector2(-2702.0 + 5.4 * i, -2645.0 + 34.0 * _hash01(i, 1.7))
		var size := Vector2(3.2 + 4.6 * _hash01(i, 3.1), 1.8 + 3.0 * _hash01(i, 5.3))
		var blob := PackedVector2Array()
		for k in 7:
			var turn := TAU * k / 7.0
			var reach := 0.7 + 0.5 * _hash01(i + k * 0.37, 7.9)
			var at := middle + Vector2(cos(turn) * size.x, sin(turn) * size.y) * reach
			blob.append(at.clamp(Vector2(-2703.6, -2647.6), Vector2(-2544.9, -2608.4)))
		_cap(blob, y + 0.03 * (i % 2), SEDUM_PATCHES[i % 3])
