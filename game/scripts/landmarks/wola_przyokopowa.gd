extends "res://scripts/landmarks/shared.gd"
## Quiet houses around Przyokopowa and Grzybowska. The site specs record which
## volumes are visible in the orbits and which fronts have a street photograph.

const WP_SITES := [
	["wp_2756", &"_build_wp_pitched", [Vector2(-3073, -69)]],
	["wp_6161", &"_build_wp_courtyard_north", [Vector2(-3064, -7)]],
	["wp_6162", &"_build_wp_courtyard_south", [Vector2(-3056, 32)]],
	["wp_2747", &"_build_wp_point", [Vector2(-3095, -111)]],
	["wp_2749", &"_build_wp_point", [Vector2(-3008, -83)]],
	["wp_2753", &"_build_wp_point", [Vector2(-3034, -132)]],
	["wp_3120", &"_build_wp_okopowa", [Vector2(-2991, -121)]],
	["wp_4380_4381", &"_build_wp_tenement", [Vector2(-2951, 83), Vector2(-2929, 86)]],
	["wp_3139_3140", &"_build_wp_low_range", [Vector2(-2917, 75), Vector2(-2922, 65)]],
	["wp_3118", &"_build_wp_showroom", [Vector2(-2972, -36)]],
	["wp_12045", &"_build_wp_new_east", [Vector2(-2978, 46)]],
	["wp_9679", &"_build_wp_new_west", [Vector2(-3006, 50)]],
	["wp_4377", &"_build_wp_hall", [Vector2(-3102, 91)]],
]
## LoD2 is replaced by the centre of its run's bounds. These centres are in
## a reentrant corner or on the former lot, outside the new wall lines.
const WP_OLD_ROOF_CENTRES := {
	"wp_2756": Vector2(-3061.33, -63.50),
	"wp_3120": Vector2(-2989.20, -108.53),
	"wp_3139_3140": Vector2(-2920.51, 62.24),
	"wp_9679": Vector2(-2995.33, 47.22),
}

# Daylight colours from the corresponding orbits and street views in the specs.
const WP_CHALK := Color("#e0ded7")
const WP_GRAVEL := Color("#8c8e90")
const WP_PLANT := Color("#70797b")
const WP_PITCH_WALL := Color("#e2dac5")
const WP_COURT_PLASTER := Color("#c5beb1")
const WP_PEACH := Color("#d2b49b")
const WP_BRICK := Color("#805447")
const WP_BLUE_ROOF := Color("#72879c")
const WP_PITCH_RAIL := Color("#a6afb0")
const WP_FLAT_DARK := 0.33
const WP_POINT_WALL := {
	"wp_2747": Color("#dcd4ba"),
	"wp_2749": Color("#cba674"),
	"wp_2753": Color("#b6a78b"),
}
const WP_POINT_WHITE := Color("#e7e6e2")
const WP_RUST := Color("#875948")
const WP_GRID := Color("#efeee8")
const WP_GRID_GREY := Color("#858784")
const WP_TIMBER := Color("#a8713f")
const WP_CLOSED_GLASS := M_PAVILION + 0.96875
const WP_SLATE := Color("#50555a")
const WP_DARK := Color("#515255")
const WP_SLAB := Color("#5f6163")
const WP_GLASS_RAIL := Color("#a3b2b9")
const WP_MULLION := Color("#303942")
const WP_CREAM := Color("#c1b8a6")
const WP_JOINERY := Color("#dfdbcf")
const WP_IRON := Color("#52413c")
const WP_GREEN := Color("#337b5d")
const WP_CHARCOAL := Color("#34373c")
const WP_NO_CAP := Color(0, 0, 0, 0)


func _find_wola_przyokopowa() -> void:
	for entry: Array in WP_SITES:
		var outlines: Array[PackedVector2Array] = []
		for at: Vector2 in entry[2]:
			var ring := _tallest_at(at)
			if not ring.is_empty():
				outlines.append(ring)
		if outlines.size() != entry[2].size():
			continue
		if entry[0] == "wp_12045":
			# The two lower mapped parts support the inset, raised upper outline.
			for at: Vector2 in [Vector2(-2977, 41), Vector2(-2978.4, 60.4)]:
				var lower := _outline_at(at)
				if not lower.is_empty() and lower != outlines[0]:
					outlines.append(lower)
		var zone: Array[PackedVector2Array] = outlines.duplicate()
		for ring: PackedVector2Array in outlines:
			var centre := _centre(ring)
			if not Geometry2D.is_point_in_polygon(centre, ring):
				zone.append(_square(centre, 0.35))
		if WP_OLD_ROOF_CENTRES.has(entry[0]):
			zone.append(_square(WP_OLD_ROOF_CENTRES[entry[0]], 0.45))
		_add_site(entry[0], zone)
		sites[-1]["quiet"] = true
		sites[-1]["builder"] = entry[1]
		if entry[0] == "wp_12045":
			sites[-1]["plinths"] = outlines.slice(1)


## A mapped mass clipped to a rectangle in the current roof frame.
func _wp_slice(ring: PackedVector2Array, limits: Rect2) -> PackedVector2Array:
	var pieces := Geometry2D.intersect_polygons(ring, _lrect(limits))
	if pieces.is_empty():
		return PackedVector2Array()
	return kit_ccw(_simplify(pieces[0], 0.075))


## Middles of the walls of `part` that lie inside `whole` (the cut between two volumes of one house),
## for `kit_plain_sides`: no window looks into the next volume.
func _wp_joints(part: PackedVector2Array, whole: PackedVector2Array) -> Array:
	var out: Array = []
	for i in part.size():
		var mid := (part[i] + part[(i + 1) % part.size()]) * 0.5
		var edge := INF
		for k in whole.size():
			edge = minf(edge, Geometry2D.get_closest_point_to_segment(mid, whole[k],
					whole[(k + 1) % whole.size()]).distance_to(mid))
		if edge > 0.3:
			out.append(mid)
	return out


## Sill heights of `count` floors, `step` metres apart, the first at `first`.
func _wp_sills(first: float, step: float, count: int) -> Array:
	var out: Array = []
	for k in count:
		out.append(first + step * k)
	return out


func _build_wp_pitched(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.075))
	_g = _ground_under(ring)
	kit_front(outline[0], outline[1])
	kit_night("flats_warm")
	var eave := _g + 23.7
	var west_eave := _g + 24.7
	var end_eave := _g + 19.1
	var long := _wp_slice(ring, Rect2(-10.0, -1.0, 60.0, 13.94))
	var west := _wp_slice(ring, Rect2(32.0, 12.94, 18.0, 12.23))
	var end := _wp_slice(ring, Rect2(32.0, 25.17, 18.0, 13.0))
	var inward := _b
	var gables: Array[Vector2] = []
	for u: float in [-1.1, 42.0]:
		# In the mapped facade frame the street is at v = 0. The old triangles had
		# their fronts at -0.18 m, inside the eave detail, and had no wall below them.
		var projection := _lrect(Rect2(u - 3.28, -1.12, 6.56, 1.48))
		long = kit_ccw(Geometry2D.merge_polygons(long, projection)[0])
		ring = kit_ccw(Geometry2D.merge_polygons(ring, projection)[0])
		gables.append(_w(u, -1.21))
	_prism(long, _g - 0.8, eave, WP_COURT_PLASTER, WP_BLUE_ROOF, M_STONE, M_STONE)
	_prism(west, _g - 0.8, west_eave, WP_COURT_PLASTER, WP_BLUE_ROOF, M_STONE, M_STONE)
	_prism(end, _g - 0.8, end_eave, WP_COURT_PLASTER, WP_BLUE_ROOF, M_STONE, M_STONE)
	# The long east ridge, the larger west corner hip and the lower return.
	_hip(11.9, 6.45, 21.3, 6.6, eave, 4.0, WP_BLUE_ROOF)
	_hip(40.9, 12.56, 7.95, 12.75, eave, 5.6, WP_BLUE_ROOF.darkened(0.11))
	_hip(39.45, 30.9, 6.55, 5.9, end_eave, 4.0, WP_BLUE_ROOF.lightened(0.07))
	for base in gables:
		kit_front(base, base + inward)
		_gable(0.0, 7.6, 0.0, 3.35, eave - 0.05, 3.2, WP_PITCH_WALL, WP_BLUE_ROOF, false)
		# Face the street in the gable's plane for the two small attic panes.
		kit_front_out(_w(0.0, -1.20), _w(0.0, 1.20), -inward)
		kit_flat(6.0, true, WP_FLAT_DARK) # Profile: flats_warm
		_wp_home_bay(0.77, eave + 0.70, 1.06, 0.30, WP_JOINERY)
		_wp_home_bay(1.63, eave + 0.70, 1.06, 0.30, WP_JOINERY)
	kit_front(outline[0], outline[1])
	for u: float in [4.7, 9.5, 15.0, 20.4, 25.6, 30.1]:
		kit_peak_dormer(_w(u, 1.9), -_b, eave + 1.13, 1.68, 1.22, 0.60, WP_BLUE_ROOF)
	for u: float in [1.5, 9.0, 17.0, 25.0, 31.0]:
		kit_chimney(u, 6.45, eave + 3.72, 1.3, WP_PITCH_WALL, 0.72)
	_wp_pitched_sides(long, ring, eave, 7, -inward)
	_wp_pitched_sides(west, ring, west_eave, 7, -inward)
	_wp_pitched_sides(end, ring, end_eave, 5, -inward)
	_collide(ring)


## Each front has its own flat ranks. The home part varies curtains and blinds within the lit flats.
func _wp_home_bay(u: float, y: float, h: float, hw: float, frame: Color, sashes := [1.0]) -> void:
	var flat := unpack_pane(_lit_flat(u, y))
	kit_home_window(u, y, h, hw, sashes, frame, PAL_GLASS_DARK, flat.y)


func _wp_pitched_sides(part: PackedVector2Array, whole: PackedVector2Array, eave: float,
		floors: int, street: Vector2) -> void:
	var joints := _wp_joints(part, whole)
	var rows := _wp_sills(_g + 4.35, 2.86, floors)
	for i in part.size():
		var a := part[i]
		var b := part[(i + 1) % part.size()]
		var width := a.distance_to(b)
		if width < 0.10 or (a + b) * 0.5 in joints:
			continue
		var normal := _out(part, a, b)
		kit_front_out(a, b, normal)
		kit_flat(6.0, true, WP_FLAT_DARK) # Profile: flats_warm
		var south := normal.dot(street) > 0.95
		var center := south and width > 25.0
		_kquad(0.0, width, _g - 0.77, _g + 3.35, 0.026, WP_BRICK)
		if south or width < 1.6:
			_kquad(0.0, width, _g + 3.35, eave, 0.026, WP_PEACH if center else WP_PITCH_WALL)
		if width < 2.72:
			continue
		kit_face(0.027)
		var axes := kit_rhythm(0.45, width - 0.45, _wp_equal_bays(width, 2.8))
		if center:
			# Four stacks between the gables, with a plain window between each pair.
			axes = kit_rhythm(0.65, width - 0.65, [0.9, 2.45, 0.9, 1, 0.85, 2.45, 0.9, 1, 0.9])
			kit_door(width * 0.09, _g, 2.75, 1.35, WP_BRICK.darkened(0.2), WP_PITCH_WALL)
			kit_door(width * 0.19, _g, 2.75, 1.35, WP_BRICK.darkened(0.2), WP_PITCH_WALL)
			kit_shop_band(width * 0.27, width - 0.40, _g + 0.28, _g + 2.92, 4.4, PAL_GLASS_DARK, 0.0)
		for k in axes.size():
			var u := axes[k]
			if not center:
				_wp_home_bay(u, _g + 1.03, 1.55, 0.57, WP_JOINERY)
			for sill: float in rows:
				if center and k in [1, 3, 5, 7]:
					var wide := k in [1, 5]
					_wp_pitched_stack(u, sill - 0.80, 3.0 if wide else 1.20)
					_wp_home_bay(u, sill - 0.70, 2.06, 1.96 if wide else 0.67, WP_JOINERY,
							[1, 1, 1, 1] if wide else [1, 1])
				else:
					_wp_home_bay(u, sill, 1.40, 0.66, WP_JOINERY)
			if center and k in [1, 3, 5, 7]:
				var half := 3.0 if k in [1, 5] else 1.20
				_kbox(u - half, u + half, 0.02, 1.28, eave - 0.13, eave - 0.04,
						Color("#aebfc6"), M_GLASS_ROOF)


func _wp_pitched_stack(u: float, y: float, half: float) -> void:
	var depth := 1.50 if half > 2.0 else 1.14
	var cut := 0.56 if half > 2.0 else 0.72
	var slab := _lpoly([[u - half, -0.02], [u + half, -0.02],
		[u + half, 0.47], [u + half - cut, depth], [u - half + cut, depth], [u - half, 0.47]])
	_prism(slab, y - 0.20, y, WP_PITCH_WALL, WP_PITCH_WALL, M_STONE, M_STONE)
	_mode = M_STONE
	for i in range(1, slab.size()):
		var a := slab[i]
		var b := slab[(i + 1) % slab.size()]
		var out := _out(slab, a, b)
		_wall(a, b, y, y + 0.67, out, WP_PITCH_WALL)
		_wall(a, b, y + 0.95, y + 1.02, out, WP_PITCH_RAIL)
		if i == 3:
			_wall(a, b, y + 0.77, y + 0.83, out, WP_PITCH_RAIL)
		var at := a.lerp(b, 0.16)
		_wall(at, at + (b - a).normalized() * 0.056, y + 0.67, y + 0.95, out, WP_PITCH_RAIL)


func _wp_equal_bays(width: float, pitch: float) -> Array:
	var rhythm: Array = []
	rhythm.resize(maxi(1, roundi((width - 1.4) / pitch)))
	rhythm.fill(1.0)
	return rhythm


func _build_wp_courtyard_north(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.075))
	_g = _ground_under(ring)
	kit_front(outline[7], outline[8])
	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	var west := _wp_slice(ring, Rect2(-24.0, -1.0, 28.8, 26.0))
	var east := _wp_slice(ring, Rect2(4.8, -1.0, 25.0, 26.0))
	var y_west := _g + 23.8
	var y_east := _g + 26.8
	_prism(west, _g - 0.8, y_west, WP_CHALK, WP_GRAVEL.lightened(0.06), M_STONE, M_STONE)
	_prism(east, _g - 0.8, y_east, WP_CHALK, WP_GRAVEL.lightened(0.06), M_STONE, M_STONE)
	_parapet(west, y_west, 0.42, WP_CHALK)
	_parapet(east, y_east, 0.47, WP_CHALK)
	for u: float in [-16.8, -11.0, -5.0, 1.0]:
		_lbox(u, 16.1, 1.25, 0.9, y_west, y_west + 0.85, WP_PLANT)
	for u: float in [7.4, 14.0, 19.5, 24.1]:
		_lbox(u, 6.7, 1.4, 1.05, y_east, y_east + 0.94, WP_PLANT)
	_lbox(-7.9, 14.63, 9.5, 0.38, y_west, y_west + 0.43, WP_PLANT.darkened(0.12))
	_lbox(15.8, 8.15, 9.4, 0.37, y_east, y_east + 0.46, WP_PLANT.darkened(0.12))
	var ends: Array = [(outline[0] + outline[1]) * 0.5, (outline[2] + outline[3]) * 0.5,
		(outline[8] + outline[9]) * 0.5]
	_wp_court_skin(west, ring, ends, 7, outline)
	_wp_court_skin(east, ring, ends, 8, outline)
	# The balcony plans return around each north-west corner, leaving the west end wall bare.
	for edge: int in [3, 7]:
		kit_front_out(outline[edge], outline[5 if edge == 3 else 8], Vector2.UP)
		var corner := _front_w
		var deck := _lpoly([[corner - 3.75, -0.06], [corner - 0.09, -0.06], [corner - 0.09, -1.38],
			[corner + 0.94, -1.38], [corner + 0.94, 1.72], [corner - 3.75, 1.72]])
		for y: float in _wp_sills(_g + 6.50, 2.95, 6):
			_prism(deck, y - 0.21, y, WP_GRID, WP_GRID, M_STONE, M_STONE)
			kit_terrace_rail(deck, y, 1.05, WP_GLASS_RAIL, PAL_ALUMINIUM, 0.075, [2, 3, 4, 5])
	kit_front_out(outline[7], outline[8], Vector2.UP)
	var terrace := _lrect(Rect2(2.3, -0.06, 13.7, 1.71))
	var terrace_y := _g + 3.54
	_prism(terrace, terrace_y - 0.27, terrace_y, WP_GRID, WP_GRID, M_STONE, M_STONE)
	kit_terrace_rail(terrace, terrace_y, 1.05, WP_GLASS_RAIL, PAL_ALUMINIUM, 0.075, [1, 2, 3])
	for u: float in [3.5, 7.7, 12.1, 15.2]:
		_lbox(u, 0.91, 0.56, 0.39, terrace_y, terrace_y + 0.27, WP_GRID_GREY)
		_lbox(u, 0.91, 0.47, 0.33, terrace_y + 0.27, terrace_y + 0.56, Color("#66734d"))
	_kquad(1.15, 16.4, _g - 0.1, terrace_y - 0.27, 0.034, WP_GRID_GREY.darkened(0.20))
	kit_face(0.034)
	kit_door(9.75, _g - 0.04, 2.52, 2.63, WP_CHARCOAL, Color("#555852"))
	kit_shop_band(1.42, 6.3, _g + 0.12, _g + 3.09, 2.45, PAL_GLASS_DARK, 0.0)
	kit_shop_band(17.4, _front_w - 0.62, _g + 0.12, _g + 3.09, 3.35, PAL_GLASS_DARK, 0.0)
	_collide(ring)


func _wp_court_skin(part: PackedVector2Array, whole: PackedVector2Array, ends: Array,
		floors: int, photo := PackedVector2Array()) -> void:
	var blank := ends + _wp_joints(part, whole)
	for i in part.size():
		var a := part[i]
		var b := part[(i + 1) % part.size()]
		var width := a.distance_to(b)
		if width < 2.65:
			continue
		var closed := false
		for at: Vector2 in blank:
			if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < 0.75:
				closed = true
				break
		if closed:
			continue
		var timber := false
		var mid := (a + b) * 0.5
		for edge: int in [4, 5, 6, 7]:
			if not photo.is_empty() and Geometry2D.get_closest_point_to_segment(
					mid, photo[edge], photo[edge + 1]).distance_to(mid) < 0.24:
				timber = true
				break
		kit_front_out(a, b, _out(part, a, b))
		kit_flat(6.0, true, WP_FLAT_DARK) # Profile: flats_warm
		var end := _w(width, 0.0)
		var west_corner := timber and _b.y < -0.8 and end.distance_to(photo[3]) < 0.42
		var corner := west_corner or (timber and _b.y < -0.8 and end.distance_to(photo[7]) < 0.42)
		# The simplified north wall includes the short, blank return at edge 3.
		var span := minf(width, _local(photo[4]).x) if west_corner else width
		var count := maxi(1, roundi(span / (3.2 if timber else 3.6)))
		var cell := span / count
		var sills := _wp_sills(_g + 3.50, 2.95, floors)
		var piers: Array = []
		for k in range(1, count):
			piers.append(cell * k)
		kit_pier_slots(piers, sills.front(), sills.back() + 2.55, 0.29, 0.119, WP_GRID, false)
		for row in floors:
			var y: float = sills[row]
			kit_ledge(0.065, span - 0.065, y - 0.20, 0.30, WP_GRID, 0.15)
			for col in count:
				var left := cell * col + 0.145
				var right := cell * (col + 1) - 0.145
				var pattern := (col + row * 2 + floori(col / 3.0)) % 5
				var flip := pattern in [1, 2]
				var pane := left + 0.43 if flip else right - 0.43
				_kquad(left, right, y + 0.10, y + 2.75, 0.029, WP_GRID_GREY)
				if corner and col == count - 1 and row > 0 and row < 7:
					kit_face(0.029)
					_wp_home_bay((left + right) * 0.5, y + 0.14, 2.30, (right - left) * 0.39,
							WP_MULLION, [1, 1, 1])
					kit_face(0.0)
					continue
				if timber:
					var wood := left + 0.99 if flip else right - 0.99
					var panel_half := 0.20 + 0.055 * pattern
					_kquad(wood - panel_half, wood + panel_half, y + 0.11, y + 2.74, 0.057, WP_TIMBER)
				_kquad(pane - 0.31, pane + 0.31, y + 0.43 + 0.11 * pattern, y + 2.52, 0.084,
						PAL_GLASS_DARK, _lit_flat(pane, y + 0.8))
		kit_ledge(0.065, span - 0.065, sills.back() + 2.75, 0.26, WP_GRID, 0.15)
		if not timber:
			for u: float in kit_rhythm(0.27, width - 0.27, _wp_equal_bays(width, 3.6)):
				_wp_home_bay(u, _g + 0.88, 1.62, 0.53, WP_JOINERY)


func _build_wp_courtyard_south(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.075))
	_g = _ground_under(ring)
	kit_front(outline[13], outline[14])
	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	var leg := _wp_slice(ring, Rect2(-15.0, -1.0, 46.0, 37.9))
	var head := _wp_slice(ring, Rect2(-15.0, 36.9, 46.0, 25.0))
	var y_leg := _g + 26.8
	var y_head := _g + 29.8
	_prism(leg, _g - 0.8, y_leg, WP_CHALK, WP_GRAVEL, M_STONE, M_STONE)
	_prism(head, _g - 0.8, y_head, WP_CHALK, WP_GRAVEL, M_STONE, M_STONE)
	_parapet(leg, y_leg, 0.47, WP_CHALK)
	_parapet(head, y_head, 0.47, WP_CHALK)
	for v: float in [4.8, 10.0, 16.0, 23.5, 31.0]:
		_lbox(7.4, v, 1.7, 1.04, y_leg, y_leg + 0.83, WP_PLANT)
	_lbox(9.58, 17.9, 0.44, 14.05, y_leg, y_leg + 0.43, WP_PLANT.darkened(0.12))
	for box: Vector4 in [Vector4(4, 43, 1.7, 2.1), Vector4(8, 51, 1.6, 2.0),
			Vector4(18, 43, 3.1, 2.2), Vector4(13, 47, 1.15, 1.7)]:
		_lbox(box.x, box.y, box.z, box.w, y_head, y_head + 1.18, WP_PLANT)
	# Carry the north block's simpler grid around the yard and keep the documented south end.
	var ends: Array = [Vector2(-3040.4, 11.8), Vector2(-3040.9, 18.9), Vector2(-3079.4, 28.5),
			(outline[13] + outline[14]) * 0.5]
	_wp_court_skin(leg, ring, ends, 8)
	_wp_court_skin(head, ring, ends, 9)
	# Grzybowska's oblique photo resolves the upper stack next to the south-west
	# pier. The trees mask the base and the rest of that end.
	kit_front_out(outline[13], outline[14], _out(outline, outline[13], outline[14]))
	kit_flat(6.0, true) # Profile: flats_warm
	for sill: float in [_g + 14.53, _g + 17.53, _g + 20.53, _g + 23.53]:
		kit_ribbon(1.25, 6.0, sill + 0.15, 2.45, 1.52, WP_PLANT, PAL_GLASS_DARK)
		kit_balcony_run(1.22, 6.04, sill, Rail.GLASS, PAL_GLASS_STEEL, WP_CHALK, 0.84)
	# The 3D view shows a grid of windows on the rest of this end.
	var axes := maxi(1, roundi((_front_w - 7.4) / 2.75))
	for k in axes:
		var u := 6.7 + (_front_w - 7.4) * (k + 0.5) / axes
		for sill: float in _wp_sills(_g + 1.15, 2.95, 9):
			_kquad(u - 0.76, u + 0.76, sill - 0.08, sill + 1.7, _face + 0.055, WP_PLANT)
			_kquad(u - 0.68, u + 0.68, sill, sill + 1.62, _face + 0.09, PAL_GLASS_DARK, _lit_flat(u, sill))
	_collide(ring)


func _build_wp_point(site: Dictionary) -> void:
	var ring: PackedVector2Array = kit_ccw(_simplify(site["zone"][0], 0.19))
	_g = _ground_under(ring)
	var top := _g + 33.4
	var wall: Color = WP_POINT_WALL[site["key"]]
	_prism(ring, _g - 0.8, top, wall, WP_SLATE, M_STONE, M_STONE)
	_parapet(ring, top, 0.46, wall.lightened(0.18))
	# The longest east edge has the same orientation on all three blocks.
	var edge := 0
	var length := 0.0
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := a.distance_to(b)
		if width > length and _out(ring, a, b).x > 0.7:
			edge = i
			length = width
	kit_front_out(ring[edge], ring[(edge + 1) % ring.size()], Vector2.RIGHT)
	kit_night("panel_estate", top - _g)
	var tan := Color("#a1917e")
	_lbox(length * 0.50, -8.8, 9.3, 1.75, top, top + 1.92, tan, M_STONE, WP_SLATE.lightened(0.12))
	_lbox(length * 0.82, -8.8, 1.10, 1.75, top, top + 0.85, tan, M_STONE, WP_SLATE)
	# Eleven low floors. The short faces read as horizontal panels with a taller centre light.
	var sills := _wp_sills(_g + 2.35, 2.8, 11)
	# This block's face origins deal fewer early-evening lit flats from the same profile.
	var dark := 0.22 if site["key"] == "wp_2753" else WP_FLAT_DARK
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		var width := kit_front_out(a, b, normal)
		kit_flat(5.5, true, dark) # Profile: panel_estate
		_kquad(0.0, width, _g - 0.77, _g + 0.60, 0.028, WP_BRICK.darkened(0.17))
		if absf(normal.y) > 0.7 and width > 12.0:
			_wp_point_end(width, sills, normal.y > 0.0 and site["key"] == "wp_2749")
			continue
		var rail := WP_RUST if site["key"] == "wp_2749" else wall.darkened(0.16)
		var axes := kit_rhythm(0.7, width - 0.7, _wp_equal_bays(width, 3.0))
		for k in axes.size():
			var u: float = axes[k]
			for row in sills.size():
				var sill: float = sills[row]
				var balcony := row > 0 and k % 3 == 1
				if balcony:
					kit_balcony_run(u - 1.03, u + 1.03, sill - 0.82, Rail.SOLID, rail, wall.darkened(0.12))
				_wp_home_bay(u, sill - 0.72 if balcony else sill, 2.07 if balcony else 1.35, 0.78, WP_CHALK)
	_collide(ring)


func _wp_point_end(width: float, sills: Array, rust_loggia: bool) -> void:
	# u runs from the viewer's left to right on an outward-facing facade.
	for row in sills.size():
		var sill: float = sills[row]
		var has_loggia := rust_loggia and row > 0
		_kquad(width * 0.16, width * 0.83, sill - 0.06, sill + 1.31, 0.031, WP_POINT_WHITE)
		kit_face(0.07)
		_wp_home_bay(width * 0.277, sill, 1.25, width * 0.106, WP_POINT_WHITE, [1, 1, 1])
		_wp_home_bay(width * (0.683 if has_loggia else 0.729), sill, 1.25, width * 0.093, WP_POINT_WHITE, [1, 1])
		_kquad(width * 0.457, width * 0.548, sill - 0.74, sill + 1.31, 0.057, Color("#8f9699"))
		_wp_home_bay(width * 0.503, sill - 0.16, 1.43, width * 0.033, WP_POINT_WHITE, [1, 1])
		if has_loggia:
			var u := width * 0.83
			_kquad(u - 0.76, u + 0.76, sill - 0.67, sill + 1.26, 0.061, WP_DARK)
			_wp_home_bay(u, sill - 0.55, 1.75, 0.65, WP_RUST)
			kit_balcony_run(u - 0.78, u + 0.78, sill - 0.71, Rail.SOLID, WP_RUST, WP_RUST.darkened(0.16), 0.46)
		kit_face(0.0)


func _build_wp_okopowa(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.10))
	_g = _ground_under(ring)
	var high_y := _g + 26.9
	var low_y := _g + 18.7
	# Diagonal join: the high pentagonal roof points into the long, lower planted wing.
	kit_front(outline[5], outline[6])
	var cut := _lpoly([[-15.0, -2.0], [47.9, -2.0], [36.3, 30.0], [-15.0, 32.0]])
	var upper: PackedVector2Array = Geometry2D.intersect_polygons(ring, cut)[0]
	var terrace: PackedVector2Array = Geometry2D.clip_polygons(ring, cut)[0]
	upper = kit_ccw(_simplify(upper, 0.075))
	terrace = kit_ccw(_simplify(terrace, 0.075))
	var deck := WP_GRAVEL.lightened(0.04)
	var wing := terrace
	var step_y := _g + 7.1
	_prism(ring, _g - 0.82, step_y, WP_DARK, WP_NO_CAP, M_STONE, M_STONE)
	_prism(upper, step_y, high_y, WP_DARK, deck, M_STONE, M_STONE)
	_mode = M_STONE
	_cap(terrace, step_y, deck)
	# The street edge stays aligned. The courtyard edge retreats at the
	# three visible terrace levels, continuing the bend in its lower wall.
	# The bands of the street and the gables; everything else on the court gets plain dark windows.
	var frame := [_o, _a, _b]
	var drawn: Array = []
	for edge: int in [0, 3, 4, 5, 6, 7, 8, 13]:
		if outline[edge].distance_to(outline[(edge + 1) % outline.size()]) > 3.1:
			drawn.append((outline[edge] + outline[(edge + 1) % outline.size()]) * 0.5)
	drawn.append(outline[5].lerp(outline[6], 0.1))
	drawn.append(outline[5].lerp(outline[6], 0.9))
	var court := {"h": 1.9, "hw": 1.1, "pitch": 3.1, "frame": WP_MULLION, "glass": PAL_GLASS_STEEL.darkened(0.2),
			"flat": 6.0, "lean": true, "every": 3, "rail": Rail.GLASS, "rail_colour": PAL_GLASS_STEEL, "slab": WP_SLAB,
			"depth": 0.8, "first": 1}
	kit_plain_sides(ring, [_g + 0.9, _g + 4.15], court, drawn)
	kit_plain_sides(upper, _wp_sills(_g + 7.9, 3.15, 6), court, drawn + _wp_joints(upper, ring))
	_o = frame[0]
	_a = frame[1]
	_b = frame[2]
	_mode = M_STONE
	var tier := 0
	for y: float in [_g + 10.9, _g + 14.25, low_y]:
		tier += 1
		var inset := tier * 0.78
		var limit := _lpoly([[32.0, -2.0], [82.0, -2.0], [82.0, 27.35 - inset],
				[44.1, 14.9 - inset], [32.0, 14.9 - inset]])
		var back := kit_ccw(_simplify(Geometry2D.intersect_polygons(terrace, limit)[0], 0.075))
		for i in terrace.size():
			var a := terrace[i]
			var b := terrace[(i + 1) % terrace.size()]
			var n := _out(terrace, a, b)
			if n.dot(_b) > 0.65 and a.distance_to(b) > 3.0:
				_wall(a, b, step_y, step_y + 0.72, n, WP_SLAB)
		_prism(back, step_y, y, WP_DARK, deck, M_STONE, M_STONE)
		var closed: Array = []
		for i in back.size():
			var n := _out(back, back[i], back[(i + 1) % back.size()])
			if n.dot(_b) < 0.65:
				closed.append((back[i] + back[(i + 1) % back.size()]) * 0.5)
		kit_plain_sides(back, [step_y + 0.85], court, closed)
		_o = frame[0]
		_a = frame[1]
		_b = frame[2]
		_mode = M_STONE
		terrace = back
		step_y = y
	_parapet(upper, high_y, 0.55, WP_SLAB)
	_parapet(terrace, low_y, 0.48, WP_SLAB)
	_lbox(12.0, 10.2, 3.7, 1.5, high_y, high_y + 1.05, WP_PLANT)
	_lbox(36.0, 6.2, 3.1, 1.5, high_y, high_y + 0.90, WP_PLANT)
	_lbox(12.0, 7.88, 9.1, 0.59, high_y, high_y + 0.51, WP_PLANT.darkened(0.14))
	_lbox(30.7, 4.03, 7.7, 0.56, high_y, high_y + 0.50, WP_PLANT.darkened(0.14))
	for box: Vector3 in [Vector3(1.0, 10.7, 0.85), Vector3(4.1, 13.5, 0.7),
			Vector3(11.0, 18.0, 0.8), Vector3(20.8, 9.6, 0.85), Vector3(25.0, 6.3, 0.75)]:
		_lbox(box.x, box.y, box.z, 0.72, high_y, high_y + 0.46, WP_PLANT)
	var inner := Geometry2D.offset_polygon(terrace, -1.0, Geometry2D.JOIN_MITER)
	if not inner.is_empty():
		for bed: Array in [[Rect2(43.0, 2.0, 34.0, 4.2), Color("#646848")],
				[Rect2(45.0, 7.3, 32.0, 7.6), Color("#835747")],
				[Rect2(58.0, 16.0, 17.0, 4.5), Color("#686849")]]:
			for patch: PackedVector2Array in Geometry2D.intersect_polygons(inner[0], _lrect(bed[0])):
				_prism(kit_ccw(_simplify(patch, 0.08)), low_y, low_y + 0.12, bed[1], bed[1], M_STONE, M_STONE)
	kit_night("flats_warm")
	var street_joint := outline[5].lerp(outline[6], 47.15 / 68.0)
	var out := _out(ring, outline[5], outline[6])
	kit_front_out(street_joint, outline[5], out)
	_wp_okopowa_bands(7, [2.0, 2.5, 1.5, 2.2, 2.0], 3.2)
	kit_shop_band(_front_w - 14.7, _front_w - 8.4, _g + 0.24, _g + 2.61, 3.2, PAL_GLASS_STEEL.darkened(0.34))
	kit_shop_band(_front_w - 4.15, _front_w - 0.45, _g + 0.24, _g + 2.61, 3.4, PAL_GLASS_STEEL.darkened(0.34))
	kit_lobby(_front_w - 8.1, _front_w - 4.5, 2.9, Color("#b8a286"))
	kit_front_out(outline[6], street_joint, out)
	_wp_okopowa_bands(5, [2.0, 2.7, 2.1], 2.9)
	for edge: int in [0, 3, 4, 13]:
		var a := outline[edge]
		var b := outline[(edge + 1) % outline.size()]
		if a.distance_to(b) < 3.1:
			continue
		kit_front_out(a, b, _out(outline, a, b))
		_wp_okopowa_bands(7, [1.0, 1.4] if _front_w > 7.0 else [1.0], 3.2)
	for edge: int in [6, 7, 8]:
		var a := outline[edge]
		var b := outline[edge + 1]
		kit_front_out(a, b, _out(outline, a, b))
		_wp_okopowa_bands(5, [1.3, 1.0] if _front_w > 8.0 else [1.0], 2.9)
	_wp_okopowa_wrap(upper, outline, [0, 1, 2, 3, 4, 5, 13], 7, 3.2, 3.31)
	_wp_okopowa_wrap(wing, outline, [5, 6, 7, 8], 5, 2.9, 3.10)
	_collide(ring)



## Recessed glazing behind the continuous slabs and glass rails.
func _wp_okopowa_bands(floors: int, groups: Array, base: float) -> void:
	kit_flat(5.8, true) # Profile: flats_warm
	var glass := PAL_GLASS_STEEL.darkened(0.14)
	var width := _front_w - 0.9
	var unit := 0.0
	for group: float in groups:
		unit += group
	var floor_h := 3.31 if floors == 7 else 3.10
	var u := 0.45
	for i in groups.size():
		var span := width * float(groups[i]) / unit
		for row in floors:
			var y := _g + base + floor_h * row
			if groups.size() >= 3 and i % 2 == 1:
				kit_ribbon(u + 0.40, u + span - 0.40, y + 0.28, 2.50, 1.7, WP_SLAB, glass.darkened(0.22))
			else:
				kit_ribbon(u + 0.12, u + span - 0.12, y + 0.34, 2.38, 1.5, WP_MULLION, glass)
		u += span


## A mitred slab and rail follow the street edges, including the short faces of the chamfer.
func _wp_okopowa_wrap(ring: PackedVector2Array, outline: PackedVector2Array, street: Array,
		floors: int, base: float, floor_h: float) -> void:
	var edges: Array = []
	for i in ring.size():
		var mid := (ring[i] + ring[(i + 1) % ring.size()]) * 0.5
		for j: int in street:
			var p := Geometry2D.get_closest_point_to_segment(mid, outline[j], outline[(j + 1) % outline.size()])
			if p.distance_to(mid) < 0.12:
				edges.append(i)
				break
	if edges.is_empty():
		return
	var rim := _ring_out(ring, 0.52)
	_mode = M_STONE
	for row in floors:
		var y := _g + base + floor_h * row
		for i: int in edges:
			var j := (i + 1) % ring.size()
			var a := rim[i]
			var b := rim[j]
			_wall(a, b, y - 0.26, y + 0.24, _out(rim, a, b), WP_SLAB)
			_quad(Vector3(ring[i].x, y + 0.24, ring[i].y), Vector3(ring[j].x, y + 0.24, ring[j].y),
					Vector3(b.x, y + 0.24, b.y), Vector3(a.x, y + 0.24, a.y), Vector3.UP, WP_SLAB.lightened(0.14))
		kit_terrace_rail(ring, y + 0.24, 1.07, WP_GLASS_RAIL, PAL_ALUMINIUM, -0.44, edges)


func _build_wp_tenement(site: Dictionary) -> void:
	var corner: PackedVector2Array = site["zone"][0]
	var east: PackedVector2Array = site["zone"][1]
	var ring := kit_ccw(_simplify(corner, 0.065))
	var wing := kit_ccw(_simplify(east, 0.09))
	_g = minf(_ground_under(ring), _ground_under(wing))
	var eave := _g + 17.4
	_prism(ring, _g - 0.88, eave, WP_CREAM, WP_SLATE, M_STONE, M_STONE)
	_prism(wing, _g - 0.88, eave, WP_CREAM.lightened(0.09), WP_SLATE, M_STONE, M_STONE)
	kit_front(east[3], corner[1])
	var w := _front_w
	_hip(w * 0.5, 6.45, w * 0.50, 6.55, eave, 2.6, WP_SLATE)
	for u: float in [2.5, 9.3, 15.2, 24.3, 30.4, 34.2]:
		kit_chimney(u, 6.45, eave + 2.28, 0.94, WP_CREAM, 0.7)
	kit_front(corner[7], corner[11])
	_hip(16.2, 7.2, 13.9, 7.35, eave, 2.25, WP_SLATE)
	for u: float in [9.0, 16.6, 23.0, 27.5]:
		kit_chimney(u, 7.2, eave + 2.0, 0.95, WP_CREAM, 0.68)
	kit_night("flats_warm")
	# Grzybowska: dark iron at the corner house and the two green stacks next door.
	kit_front_out(corner[0], corner[1], _out(corner, corner[0], corner[1]))
	_wp_tenement_rows([1.0, 0.9, 0.8, 0.9, 1.15, 0.92], [1, 4], WP_IRON, Rail.IRON)
	kit_front_out(east[3], east[4], _out(east, east[3], east[4]))
	_wp_tenement_rows([1.25, 0.85, 0.82, 1.25], [0, 3], WP_GREEN, Rail.SOLID)
	# The Przyokopowa wing uses two stretches of the mapped street wall.
	for edge: int in [7, 9, 10]:
		kit_front_out(corner[edge], corner[edge + 1], _out(corner, corner[edge], corner[edge + 1]))
		if edge == 7:
			_wp_tenement_rows([1.1, 0.85], [0], WP_IRON, Rail.IRON)
		elif edge == 9:
			_wp_tenement_rows([0.8, 1.15, 0.85], [1], WP_IRON, Rail.IRON)
		else:
			_wp_tenement_rows([1.2, 0.8, 0.85, 1.2, 0.85, 0.85], [0, 3], WP_IRON, Rail.IRON)
	# Three casement stacks follow individual facets of the broad rounded corner.
	var rows := [_g + 4.64, _g + 7.87, _g + 11.10, _g + 14.33]
	for edge: int in [2, 4, 6]:
		kit_front_out(corner[edge], corner[edge + 1], _out(corner, corner[edge], corner[edge + 1]))
		kit_flat(5.4, true) # Profile: flats_warm
		kit_casements([_front_w * 0.5], rows, 1.64, minf(0.64, _front_w * 0.38), WP_JOINERY,
				PAL_GLASS_DARK, Bars.MULLION, false)
		if edge == 6:
			kit_lobby(0.16, _front_w - 0.16, 2.84, Color("#b29c7b"), true)
	# The yard sides: plain rows, no balconies.
	var look := {"h": 1.55, "hw": 0.58, "pitch": 2.9, "frame": WP_JOINERY, "flat": 5.4, "lean": true}
	var drawn: Array = _wp_joints(ring, corner)
	for edge: int in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]:
		drawn.append((corner[edge] + corner[edge + 1]) * 0.5)
	kit_plain_sides(ring, _wp_sills(_g + 1.4, 3.23, 5), look, drawn)
	kit_plain_sides(wing, _wp_sills(_g + 1.4, 3.23, 5), look, [(east[3] + east[4]) * 0.5])
	_collide(ring)
	_collide(wing)


## Repeated upper rows over a darker ground floor. Glass doors and slabs share a stack.
func _wp_tenement_rows(rhythm: Array, stacks: Array, rail: Color, kind: int) -> void:
	kit_flat(5.4, true) # Profile: flats_warm
	var columns := kit_rhythm(0.39, _front_w - 0.40, rhythm)
	for i in columns.size():
		var u: float = columns[i]
		if i in stacks:
			for floor_i in 4:
				var y := _g + 3.68 + 3.23 * floor_i
				kit_casement(u, y + 0.08, 2.18, 0.65, WP_JOINERY, PAL_GLASS_DARK, Bars.MULLION, false)
				kit_balcony_run(u - 0.88, u + 0.88, y, kind, rail, WP_CREAM.darkened(0.22), 0.83)
		else:
			kit_casements([u], [_g + 4.64, _g + 7.87, _g + 11.10, _g + 14.33], 1.60,
					0.56, WP_JOINERY, PAL_GLASS_DARK, Bars.MULLION, false)
	kit_casements(columns, [_g + 1.12], 1.39, 0.49, WP_JOINERY.darkened(0.15), PAL_GLASS_DARK,
			Bars.NONE, false, WP_NO_CAP, [], false)
	kit_ledge(0.09, _front_w - 0.09, _g + 0.01, 0.43, WP_CREAM.darkened(0.29), 0.07)


func _build_wp_low_range(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var front := kit_ccw(_simplify(outline, 0.08))
	var rear := kit_ccw(_simplify(site["zone"][1], 0.08))
	_g = minf(_ground_under(front), _ground_under(rear))
	var wall := Color("#cac6b9")
	var roof := Color("#565e68")
	_prism(front, _g - 0.8, _g + 13.2, wall, roof, M_STONE, M_STONE)
	_prism(rear, _g - 0.8, _g + 7.1, wall, roof, M_STONE, M_STONE)
	_parapet(front, _g + 13.2, 0.34, wall.darkened(0.13))
	_parapet(rear, _g + 7.1, 0.26, wall.darkened(0.13))
	kit_front_out(outline[4], outline[5], _out(outline, outline[4], outline[5]))
	kit_night("public_dark")
	kit_flat(0.0) # Profile: public_dark
	var cols := kit_rhythm(0.31, _front_w - 0.30, [1, 1, 1, 1, -0.22, 1, 1, 1, 1, -0.22, 1, 1, 1, 1])
	kit_casements(cols, [_g + 4.41, _g + 7.23, _g + 10.04], 1.30, 0.76, Color("#d9d4c8"),
			PAL_GLASS_DARK, Bars.MULLION, false)
	kit_shop_band(1.0, _front_w - 1.0, _g + 0.62, _g + 2.6, 3.9, PAL_GLASS_DARK, 0.0)
	var look := {"h": 1.3, "hw": 0.74, "pitch": 2.9, "frame": Color("#d9d4c8"), "lean": true}
	kit_plain_sides(front, _wp_sills(_g + 1.6, 2.81, 4), look, [(outline[4] + outline[5]) * 0.5])
	kit_plain_sides(rear, _wp_sills(_g + 1.6, 2.81, 2), look)
	_collide(front)
	_collide(rear)


func _build_wp_showroom(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.085))
	_g = _ground_under(ring)
	kit_front(outline[17], outline[18])
	var split := _front_w
	var west := _wp_slice(ring, Rect2(-12.0, -2.0, 12.0, 24.0))
	var middle := _wp_slice(ring, Rect2(0.0, -2.0, split, 24.0))
	var corner := _wp_slice(ring, Rect2(split, -2.0, 12.0, 24.0))
	var render := Color("#d8dbd6")
	var roof := Color("#555c65")
	var steel := Color("#272a30")
	_wp_showroom_roof(west, render, roof)
	_prism(middle, _g - 0.8, _g + 7.7, render, roof, M_STONE, M_STONE)
	_prism(corner, _g - 0.8, _g + 7.7, steel, roof, M_STONE, M_STONE)
	# Keep the roof plant in its original frame.
	kit_front(outline[18], outline[19])
	_lbox(-6.9, 7.4, 1.25, 1.0, _g + 11.03, _g + 12.1, WP_PLANT)
	kit_night("public_dark")
	kit_flat(0.0) # Profile: public_dark
	var look := {"h": 2.02, "hw": 1.0, "pitch": 3.7, "frame": steel, "lean": true, "lights": false}
	kit_plain_sides(west, _wp_sills(_g + 0.80, 3.41, 3), look,
			_wp_joints(west, ring) + [(outline[15] + outline[16]) * 0.5])
	var floor_glow := pack_pane(PANE_RETAIL, 0.16, 0.74)
	kit_front_out(outline[15], outline[16], Vector2.UP)
	for y: float in _wp_sills(_g + 0.68, 3.41, 3):
		kit_curtain_grid(_front_w * 0.285, _front_w * 0.715, [y, y + 2.20], 1, PAL_GLASS_DARK, steel,
				[], floor_glow, 0.084, 0.11, y < _g + 2.0)
	kit_front_out(outline[17], outline[18], Vector2.UP)
	kit_curtain_grid(0.53, _front_w - 0.44, [_g + 0.30, _g + 3.40, _g + 6.71], 4,
			PAL_GLASS_DARK, steel, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)],
			floor_glow, 0.09, 0.15)
	for edge: int in [18, 19, 0]:
		var a := outline[edge]
		var b := outline[(edge + 1) % outline.size()]
		var w := kit_front_out(a, b, _out(outline, a, b))
		kit_curtain_grid(0.14, w - 0.14, [_g + 0.17, _g + 3.39], maxi(2, roundi(w / 1.85)),
				PAL_GLASS_DARK, steel, [], floor_glow, 0.095, 0.10, true)
		kit_curtain_grid(0.14, w - 0.14, [_g + 4.17, _g + 6.47], maxi(2, roundi(w / 1.75)),
				PAL_GLASS_DARK, steel)
		_kquad(0.07, w - 0.07, _g + 3.39, _g + 4.17, 0.076, steel.lightened(0.07))
		_kquad(0.035, w - 0.035, _g + 6.55, _g + 7.69, 0.031, Color("#8a8c8d"))
	# Two steel arms run from the building to the free-standing corner post.
	var nose := outline[19] + Vector2(1.74, -1.80)
	var beam_y := _g + 7.29
	var near_north := outline[18].lerp(outline[19], 0.09)
	var arms := PackedVector2Array([near_north, nose, outline[19].lerp(outline[0], 0.78)])
	for strip: PackedVector2Array in Geometry2D.offset_polyline(arms, 0.26, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT):
		_prism(kit_ccw(strip), beam_y - 0.26, beam_y + 0.26, steel, steel, M_STONE, M_STONE)
		_soffit(strip, beam_y - 0.26, steel)
	for post: Vector2 in [nose, near_north.lerp(nose, 0.12)]:
		_beam(Vector3(post.x, _g - 0.13, post.y), Vector3(post.x, beam_y - 0.25, post.y), 0.34, steel)
		_collide(_square(post, 0.2))
	# The flags stand on the corner by the junction (photo from the north-east).
	kit_front_out(outline[19], outline[0], Vector2.RIGHT)
	var north := 1.0 if _w(0.0, 0.0).distance_to(outline[19]) > 1.0 else -1.0
	for i in 3:
		var u := (_front_w if north > 0.0 else 0.0) + north * (1.2 - i * 1.08)
		var v := 5.2 + i * 0.32
		var y := _g + 8.43 - 0.21 * i
		_kbox(u - 0.035, u + 0.035, v - 0.035, v + 0.035, _g - 0.38, y, PAL_ALUMINIUM)
		_collide(_square(_w(u, v), 0.1))
		for side: float in [-1.0, 1.0]:
			_wall(_w(u, v), _w(u, v + 0.89), y - 2.74, y - 0.12, side * _a, Color("#393245"))
	_collide(ring)


func _wp_showroom_roof(west: PackedVector2Array, render: Color, roof: Color) -> void:
	var top := _g + 11.5
	var raised := PackedVector3Array()
	_prism(west, _g - 0.8, top - 0.80, render, WP_NO_CAP, M_STONE)
	for at: Vector2 in west:
		raised.append(Vector3(at.x, top - clampf((at.y + 42.8) * 0.055, 0.0, 0.79), at.y))
	_mode = M_STONE
	for i in west.size():
		var j := (i + 1) % west.size()
		var a := raised[i]
		var b := raised[j]
		var out := _out(west, west[i], west[j])
		_quad(Vector3(a.x, top - 0.80, a.z), Vector3(b.x, top - 0.80, b.z), b, a,
				Vector3(out.x, 0.0, out.y), render)
	var triangles := Geometry2D.triangulate_polygon(west)
	for i in range(0, triangles.size(), 3):
		var a := raised[triangles[i]]
		var b := raised[triangles[i + 1]]
		var c := raised[triangles[i + 2]]
		var normal := (b - a).cross(c - a).normalized()
		_tri(a, b, c, normal if normal.y > 0.0 else -normal, roof,
				Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, -1.0)


func _build_wp_new_east(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.09))
	_g = _ground_under(ring)
	kit_front(ring[0], ring[1])
	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	_prism(ring, _g + 3.3, _g + 30.7, WP_CHALK, WP_GRAVEL.lightened(0.03), M_STONE, M_STONE)
	_mode = M_STONE
	_soffit(ring, _g + 3.3, WP_CHALK.darkened(0.28))
	for part: PackedVector2Array in site["plinths"]:
		var plinth := kit_ccw(_simplify(part, 0.055))
		var south := _centre(part).y > 56.0
		_prism(plinth, _g - 0.85, _g + 3.3, WP_GRID if south else WP_CHARCOAL, WP_GRAVEL, M_STONE, M_STONE)
		if not south:
			for edge: int in [7, 9]:
				var a := part[edge]
				var b := part[edge + 1]
				var w := kit_front_out(a, b, _out(part, a, b))
				kit_curtain_grid(0.11, w - 0.11, [_g + 0.07, _g + 2.43, _g + 3.26],
						maxi(2, roundi(w / 1.58)), Color("#4e5d61"), WP_MULLION)
		_collide_low(plinth, 3.3)
	# A freestanding slatted gate spans the mapped gap between the two bases.
	var gate := kit_front_out(Vector2(-2974.34, 58.88), Vector2(-2973.47, 52.62), Vector2.RIGHT)
	kit_railing(0.0, gate, _g - 0.02, _g + 2.0, WP_CHARCOAL, 0.19, 0.074)
	for u: float in [0.07, gate * 0.50, gate - 0.07]:
		_kbox(u - 0.055, u + 0.055, -0.13, 0.11, _g - 0.16, _g + 2.06, WP_CHARCOAL)
	_collide_span(_lrect(Rect2(0.0, -0.07, gate, 0.14)), _g - 0.16, _g + 2.06)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var normal := _out(ring, a, b)
		if a.distance_to(b) > 2.6:
			var width := kit_front_out(a, b, normal)
			if normal.y > 0.88:
				for slot: Vector3 in [Vector3(0.22, 16.4, 6.2), Vector3(0.48, 5.9, 7.8), Vector3(0.76, 22.6, 7.55)]:
					var u := width * slot.x
					_kquad(u - 0.068, u + 0.068, _g + slot.y, _g + slot.y + slot.z, 0.031, WP_MULLION)
				continue
			kit_night("flats_warm")
			kit_flat(6.4, true, WP_FLAT_DARK)
			_wp_checker(width, _g + 3.3, 3.04, 9, 2)
	kit_roof_parapet_ring(kit_ccw(ring), _ring_out(kit_ccw(ring), -0.4), _g + 30.72, _g + 30.72, _g + 31.35,
			WP_CHALK, WP_CHALK.lightened(0.05), true)
	_wp_new_plant(ring, _g + 30.72)
	_collide_span(ring, _g + 3.3, _g + 6.0)


## The two blocks share a grid, with charcoal window cells and recessed glazed loggias.
func _wp_checker(width: float, y: float, step: float, floors: int, dark_rows: int, wide_loggias := false) -> void:
	var count := maxi(1, roundi(width / 3.25))
	var cell := width / count
	var front := 0.42
	for row in floors:
		var at := y + step * row
		var frame := WP_CHARCOAL if row < dark_rows else WP_GRID
		var low := at + 0.16
		var high := at + step - 0.14
		kit_ledge(0.06, width - 0.06, at - 0.14, 0.3, frame, front + 0.05)
		var k := 0
		while k < count:
			var left := cell * k + 0.16
			var loggia := (k + row) % 2 == 0
			var double := wide_loggias and loggia and k + 1 < count and (row + k * 2) % 5 == 2
			var next := k + (2 if double else 1)
			var right := cell * next - 0.16
			var u := (left + right) * 0.5
			if loggia:
				kit_deep_loggia(left, right, low, high, front, 0.05, WP_CHALK.darkened(0.12), WP_MULLION,
						PAL_GLASS_DARK, _lit_flat(u, at + 1.0))
				if double:
					_kquad(u - 0.025, u + 0.025, low + 0.1, high - 0.05, 0.17, WP_MULLION)
				_kquad(left, right, low, low + 1.0, front - 0.04, WP_GLASS_RAIL, WP_CLOSED_GLASS)
				_kquad(left, right, low + 0.96, low + 1.02, front - 0.01, WP_MULLION)
			else:
				_kquad(left, right, low, high, front - 0.10, WP_CHARCOAL)
				var pane := right - 0.12 - minf(1.25, (right - left) * 0.45)
				_kquad(pane, right - 0.12, low + 0.1, high - 0.25, front - 0.07,
						PAL_GLASS_DARK, _lit_flat(u, at + 1.0))
				_kquad(pane - 0.04, right - 0.08, low + 0.05, low + 0.95, front - 0.04,
						WP_GLASS_RAIL, WP_CLOSED_GLASS)
			if next < count:
				var pier := frame
				if row < dark_rows and next % 4 in [1, 2]:
					pier = WP_GRID
				# The loggia cheeks already close the sides of the pier.
				_kquad(right, right + 0.32, low, high, front, pier)
			k = next
	kit_ledge(0.06, width - 0.06, y + step * floors - 0.14, 0.25, WP_GRID, front + 0.05)


## Two short rows of plant and a stair head on a new block's deck.
func _wp_new_plant(ring: PackedVector2Array, deck: float) -> void:
	_o = _centre(ring)
	_a = (ring[1] - ring[0]).normalized() if ring[0].distance_to(ring[1]) > 8.0 else Vector2.DOWN
	_b = Vector2(-_a.y, _a.x)
	_lbox(-5.0, 0.0, 2.2, 1.7, deck, deck + 2.3, WP_CHALK.darkened(0.12), M_STONE, WP_PLANT)
	for u: float in [-0.5, 1.7, 3.9, 6.1]:
		_lbox(u, -1.3, 0.85, 0.7, deck, deck + 1.0, WP_PLANT.lightened(0.18), M_STONE, WP_PLANT)
		_lbox(u, 1.4, 0.85, 0.55, deck, deck + 0.75, WP_PLANT, M_STONE, WP_SLATE)


func _build_wp_new_west(site: Dictionary) -> void:
	var ring: PackedVector2Array = kit_ccw(_simplify(site["zone"][0], 0.08))
	_g = _ground_under(ring)
	kit_front(ring[0], ring[1])
	kit_night("flats_warm")
	kit_flat(6.0, true) # Profile: flats_warm
	_prism(ring, _g - 0.85, _g + 27.4, WP_CHALK, WP_GRAVEL.darkened(0.07), M_STONE, M_STONE)
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var width := kit_front_out(a, b, _out(ring, a, b))
		kit_flat(6.0, true, WP_FLAT_DARK) # Profile: flats_warm
		if width > 2.1:
			_wp_checker(width, _g + 0.35, 2.99, 9, 0, true)
		kit_face(-0.16)
		kit_railing(0.13, width - 0.13, _g + 27.61, _g + 28.26, WP_CHARCOAL, 2.25, 0.055)
	kit_roof_parapet_ring(kit_ccw(ring), _ring_out(kit_ccw(ring), -0.30), _g + 27.42, _g + 27.42, _g + 27.64,
			WP_CHARCOAL, WP_SLATE, true)
	_collide(ring)


func _build_wp_hall(site: Dictionary) -> void:
	var outline: PackedVector2Array = site["zone"][0]
	var ring := kit_ccw(_simplify(outline, 0.08))
	_g = _ground_under(ring)
	kit_front(outline[13], outline[14])
	kit_night("industrial")
	kit_flat(0.0) # Profile: industrial
	var roof := Color("#777c80")
	var wall := Color("#a9cfe6")
	var low_y := _g + 4.3
	_prism(ring, _g - 0.65, low_y, wall, roof, M_STONE, M_STONE)
	kit_barrel_roof(Rect2(-0.50, 0.1, 31.7, 11.8), low_y, 1.88, 0.90, Color("#c1d7df"), roof)
	kit_barrel_roof(Rect2(-0.02, 11.93, 30.69, 9.88), low_y, 1.2, 0.0, wall, roof.darkened(0.09))
	for u: float in [11.7, 14.1, 17.2]:
		_lbox(u, 6.0, 0.57, 0.63, low_y + 2.70, low_y + 3.16, WP_PLANT)
	var doors := Color("#39739e")
	var done: Array = []
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if maxf(out.x, out.y) < 0.73 or a.distance_to(b) < 5.0:
			continue
		done.append((a + b) * 0.5)
		var width := kit_front_out(a, b, out)
		var bays := kit_rhythm(0.30, width - 0.30, _wp_equal_bays(width, 4.6))
		for k in bays.size():
			var u := bays[k]
			if k % 3 == 0:
				kit_casement(u, _g + 1.69, 1.26, 1.22, WP_GRID, PAL_GLASS_DARK,
						Bars.MULLION, false, WP_NO_CAP, false)
			else:
				kit_door(u, _g - 0.06, 2.75, 1.48, WP_GRID, doors)
				_kquad(u - 1.44, u + 1.44, _g + 1.89, _g + 2.24, 0.078, doors.darkened(0.26))
	kit_plain_sides(ring, [_g + 1.75], {"h": 1.35, "hw": 1.24, "pitch": 4.55,
			"frame": WP_GRID, "lean": true, "lights": false}, done)
	_collide_low(ring, 4.3)
